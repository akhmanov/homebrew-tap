"""Advance the pinned formula only after checking a complete stable release."""

import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

REPO = 'akhmanov/noxlet'
TARGETS = ('aarch64-apple-darwin', 'aarch64-alpine-linux-musl', 'x86_64-alpine-linux-musl')
VERSION = r'\d+\.\d+\.\d+'


def update(formula, release, directory):
    tag = release['tag_name']
    if release['draft'] or release['prerelease'] or not re.fullmatch('v' + VERSION, tag):
        raise ValueError('Expected a stable vX.Y.Z release')
    version = tag[1:]
    current = re.search(r'version "(' + VERSION + ')"', formula)[1]
    if tuple(map(int, version.split('.'))) < tuple(map(int, current.split('.'))):
        raise ValueError('Refusing to downgrade the formula')
    assets = {asset['name']: asset['digest'] for asset in release['assets']}
    result = formula.replace(f'version "{current}"', f'version "{version}"')
    for target in TARGETS:
        name = f'noxlet-{version}-{target}.tar.gz'
        archive = directory / name
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        checksum = directory / (name + '.sha256')
        if (assets[name] != 'sha256:' + digest or checksum.read_text().split() != [digest, name]
                or assets[checksum.name] != 'sha256:' + hashlib.sha256(checksum.read_bytes()).hexdigest()):
            raise ValueError(f'Checksum mismatch: {name}')
        pattern = r'(-' + re.escape(target) + r'\.tar\.gz"\s+sha256 ")[a-f0-9]{64}"'
        result, count = re.subn(pattern, rf'\g<1>{digest}"', result)
        if count != 1:
            raise ValueError(f'Expected exactly one URL for {target}')
    if version == current and formula != result:
        raise ValueError('Refusing to change an existing release digest')
    return result


if __name__ == '__main__':
    release = json.loads(subprocess.check_output(['gh', 'api', f'repos/{REPO}/releases/latest']))
    path = Path('Formula/noxlet.rb')
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(['gh', 'release', 'download', '-R', REPO, '-D', tmp,
                        '-p', 'noxlet-*.tar.gz*', '--', release['tag_name']], check=True)
        result = update(path.read_text(), release, Path(tmp))
    path.write_text(result)
