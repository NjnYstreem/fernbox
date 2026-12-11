"""Disposable API smoke test, no systemd, no production files, stdlib only."""
import hashlib, io, json, os, pathlib, shutil, socket, subprocess, tempfile, time, urllib.error, urllib.parse, urllib.request, zipfile

SOURCE = pathlib.Path(__file__).resolve().parents[1] / 'app'

def main():
    with tempfile.TemporaryDirectory(prefix='fernbox-smoke-') as tmp:
        base = pathlib.Path(tmp); app = base / 'app'; shutil.copytree(SOURCE, app, ignore=shutil.ignore_patterns('config.json'))
        data = base / 'data'; data.mkdir(mode=0o700); (data / '.fernbox').write_text('test-only-marker')
        with socket.socket() as s:
            s.bind(('127.0.0.1', 0)); port = s.getsockname()[1]
        password = 'disposable-test-password'; salt = 'disposable-test-salt'
        digest = hashlib.scrypt(password.encode(), salt=salt.encode(), n=16384, r=8, p=1, dklen=64).hex()
        (app / 'config.json').write_text(json.dumps(dict(root=str(data), marker='test-only-marker', salt=salt, password=digest, limit=10_000_000, reserve=0, port=port)))
        log = (base / 'server.log').open('w+')
        proc = subprocess.Popen(['node', str(app / 'server.mjs')], stdout=log, stderr=log)
        cookie = ''
        def req(path, method='GET', payload=None, headers=None):
            h = {'X-Cloud':'1'}
            if cookie: h['Cookie'] = cookie
            if isinstance(payload, dict):
                payload = json.dumps(payload).encode(); h['Content-Type']='application/json'
            h.update(headers or {})
            request = urllib.request.Request(f'http://127.0.0.1:{port}'+path, data=payload, headers=h, method=method)
            try:
                with urllib.request.urlopen(request, timeout=8) as r: return r.status, r.headers, r.read()
            except urllib.error.HTTPError as r: return r.code, r.headers, r.read()
        def expect(path, status=200, **kw):
            result=req(path, **kw)
            assert result[0]==status, (path, result[0], result[2][:300])
            return result
        def action(a, **kw): return expect('/api/action', method='POST', payload={'action':a,**kw})
        try:
            for _ in range(60):
                if proc.poll() is not None: raise RuntimeError('Server exited')
                try: expect('/api/status', 401); break
                except (urllib.error.URLError, TimeoutError): time.sleep(.1)
            else: raise RuntimeError('Startup timeout')
            assert b'Fernbox' in expect('/')[2]
            assert json.loads(expect('/manifest.json')[2])['name']=='Fernbox'
            expect('/config.json',401)
            expect('/api/login',401,method='POST',payload={'password':'wrong'})
            _, headers, _=expect('/api/login',method='POST',payload={'password':password})
            cookie=headers['Set-Cookie'].split(';')[0]
            expect('/config.json',404)
            expect('/api/v26/health')
            action('folder',name='Test folder',parent='')
            rows=json.loads(expect('/api/list?mode=all')[2]); folder=next(r['id'] for r in rows if r['name']=='Test folder')
            original=b'hello from a disposable test\n'*200
            query=urllib.parse.urlencode({'name':'example.txt','parent':folder})
            expect('/api/upload?'+query,method='POST',payload=original,headers={'Content-Type':'text/plain'})
            rows=json.loads(expect('/api/list?mode=all')[2]); fid=next(r['id'] for r in rows if r['name']=='example.txt')
            file_url='/api/file?id='+fid
            assert expect(file_url)[2]==original
            assert expect(file_url,206,headers={'Range':'bytes=-16'})[2]==original[-16:]
            archive=expect('/api/zip?id='+folder)[2]
            with zipfile.ZipFile(io.BytesIO(archive)) as z: assert z.read('Test folder/example.txt')==original and z.testzip() is None
            action('trash',id=fid); expect(file_url,400)
            action('restore',id=fid); assert expect(file_url)[2]==original
            expect('/api/action',400,method='POST',payload={'action':'purge','id':fid,'confirm':'DELETE'})
            action('trash',id=fid); action('purge',id=fid,confirm='DELETE'); expect(file_url,400)
            expect('/api/logout',method='POST',payload={}); expect('/api/status',401)
            print('PASS: fresh database, branding, login, protected config/API, health, folder creation, upload, exact download, suffix range, ZIP, recycle, restore, purge guard, purge, logout')
        finally:
            proc.terminate()
            try: proc.wait(timeout=5)
            except subprocess.TimeoutExpired: proc.kill(); proc.wait()
            log.seek(0); print(log.read()); log.close()

if __name__=='__main__': main()
