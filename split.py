"""Export the learner's materials into a new directory. Python 3.10+, stdlib only."""
from pathlib import Path
import argparse
from shutil import copyfile
base=Path(__file__).resolve().parent
manifest={'project.godot':'starter/kit.godot','brief.md':'brief.md','LICENSE.md':'LICENSE.md'}
for name in ('look.gd','look.tscn','nib.gd','cast.gd','roof.gd','README.md'):
    manifest['starter/'+name]='starter/'+name
def export(target):
    out=Path(target).resolve()
    if out.is_relative_to(base) or out.exists():raise FileExistsError('Choose a new folder outside the master project.')
    for src in manifest.values():
        f=base/src
        if not f.is_file() or f.is_symlink() or not f.resolve().is_relative_to(base):raise ValueError(src)
    out.mkdir()
    (out/'starter').mkdir()
    for key,origin in manifest.items():
        copyfile(base/origin,out/key)
        if (out/key).read_bytes()!=(base/origin).read_bytes():raise IOError(key)
    print('RESULT PASS | STORMFOLD STARTER |',len(manifest),'files | material scene and brief')
if __name__=='__main__':
    parser=argparse.ArgumentParser(description='Build an isolated pose book.')
    parser.add_argument('target')
    export(parser.parse_args().target)
