"""Preview by default. Restore a logged set of desktop files only, never extract a tar."""
from pathlib import Path
import argparse, os, subprocess, shutil, tempfile, tarfile, re
from collections import Counter

def require(ok,msg):
    if not ok: raise SystemExit(msg)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive',type=Path)
    parser.add_argument('--apply',action='store_true')
    args=parser.parse_args()
    h=Path.home().resolve()
    require(os.getuid()!=0 and h.name!='alykard','Use the original desktop account without sudo')
    m=re.fullmatch(r'desktop-backup-(\d{8}-\d{6})-.+\.tar',args.archive.name)
    require(m,'Unexpected archive name')
    stamp=m[1]
    suffix='.bak.'+stamp
    state=Path(os.environ.get('XDG_STATE_HOME') or h/'.local/state')/'angelos'
    log=(state/f'install-{stamp}.log').read_text()
    names={l.split('backup: ~/',1)[1] for l in log.splitlines() if 'backup: ~/' in l and l.endswith(suffix)}
    require(names,'Missing backup records')
    src=h/'AngelOS-Dotfiles'
    remote=subprocess.check_output(['git','-C',src,'remote','get-url','origin'],text=True).strip()
    require(remote.lower().removesuffix('.git').rstrip('/') in ('https://github.com/mixadods/angelos-dotfiles','git@github.com:mixadods/angelos-dotfiles'),'Check original repository origin')
    marker=h/'.config/angelos/dotfiles-source'
    require(marker.resolve()==marker and marker.is_file() and 'AlykardOS-Dotfiles' in marker.read_text(),'Check update source first')
    files={}
    with tarfile.open(args.archive,'r:') as archive:
        entries=archive.getmembers()
        require(len(entries)==len(names) and {x.name for x in entries}==names,'Archive and log differ')
        for x in entries:
            p=h/x.name
            dst=h/x.name[:-len(suffix)]
            require(x.name.startswith(('.config/niri/cfg/','.config/quickshell/angelos/','.local/bin/')) and '..' not in p.parts and p.resolve()==p and dst.resolve()==dst and x.isfile() and p.is_file() and dst.is_file(),'Unexpected or missing file: '+x.name)
            require(archive.extractfile(x).read()==p.read_bytes(),'Backup differs: '+x.name)
            files[dst]=p
    print('Verified:',len(files),Counter('/'.join(p.relative_to(h).parts[:2]) for p in files))
    print('Update source:',src)
    if not args.apply:
        print('Preview only. No changes.')
        return
    require(not os.getenv('WAYLAND_DISPLAY') and not os.getenv('DISPLAY'),'Log out and use a text console')
    for proc in ('niri','quickshell','qs'):
        require(subprocess.run(['pgrep','-u',str(os.getuid()),'-x',proc],stdout=subprocess.DEVNULL).returncode==1,'Desktop still running: '+proc)
    snap=Path(tempfile.mkdtemp(prefix='before-restore-',dir=h))
    print('Current files saved under:',snap,flush=True)
    def copy(a,b):
        b.parent.mkdir(parents=True,exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=b.parent,delete=False) as tmp:
            name=Path(tmp.name)
        try:
            shutil.copy2(a,name)
            os.replace(name,b)
        finally: name.unlink(missing_ok=True)
    for dst in [*files,marker]:
        copy(dst,snap/dst.relative_to(h))
    new=snap/'source.new'
    new.write_text(f'repo={src}\nremote={remote}\n')
    files[marker]=new
    done=[]
    try:
        for dst,backup in files.items():
            done.append(dst)
            copy(backup,dst)
        subprocess.run(['niri','validate','-c',h/'.config/niri/config.kdl'],check=True)
    except BaseException:
        for dst in reversed(done): copy(snap/dst.relative_to(h),dst)
        raise
    print('Restored logged files and update source. Other files left intact.')

if __name__=='__main__': main()
