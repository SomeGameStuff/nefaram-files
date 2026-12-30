#!/usr/bin/env python3
"""Package only the separately reviewed public MO2 tree, with both ownership checks."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import zipfile

def main():
    project=Path(__file__).resolve().parents[1]
    repo=project.parent
    public=project/'Public'
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,default=repo/'artifacts/Actually-Hard-Mode-MO2-0.3.0.zip')
    args=parser.parse_args()
    output=args.output.resolve()
    if output.exists(): raise ValueError('Choose a new output path; existing artifacts are not overwritten.')
    files=sorted(f for f in public.rglob('*') if f.is_file())
    if not files or not (public/'fomod/ModuleConfig.xml').is_file(): raise ValueError('Missing public installer inputs.')
    if any(f.suffix.lower() in {'.psc','.swf','.bsa','.zip','.java','.cs','.pyc','.cmd','.bat','.ps1','.py','.exe'} or '__pycache__' in f.parts for f in files):
        raise ValueError('Unexpected developer or dependency file in the public runtime tree.')
    checker=repo/'tools/check-owned-files.py'
    subprocess.run([sys.executable,str(checker),'--paths-stdin'],input=json.dumps([str(f) for f in files]),text=True,check=True,cwd=repo)
    output.parent.mkdir(parents=True,exist_ok=True)
    with output.open('xb') as target:
        with zipfile.ZipFile(target,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
            for file in files:
                info=zipfile.ZipInfo(file.relative_to(public).as_posix(),date_time=(2026,12,30,0,0,0))
                info.compress_type=zipfile.ZIP_DEFLATED
                info.external_attr=0o100644<<16
                archive.writestr(info,file.read_bytes())
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None: raise ValueError('ZIP integrity failure.')
        if len(archive.namelist())!=len(set(n.casefold() for n in archive.namelist())): raise ValueError('Duplicate ZIP member.')
        if len(archive.namelist())!=len(files): raise ValueError('Incomplete ZIP.')
        for file in files:
            if archive.read(file.relative_to(public).as_posix())!=file.read_bytes(): raise ValueError('ZIP payload mismatch.')
    subprocess.run([sys.executable,str(checker),'--archive',str(output),'--project',public.relative_to(repo).as_posix()],check=True,cwd=repo)
    print(f'MO2 installer: {len(files)} reviewed files; {output.stat().st_size:,} bytes.')
    print(output)

if __name__=='__main__':
    try: main()
    except (OSError,ValueError,subprocess.CalledProcessError,zipfile.BadZipFile) as exc: raise SystemExit(f'Package not approved for upload: {exc}')
