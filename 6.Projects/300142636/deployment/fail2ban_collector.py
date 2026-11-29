#!/usr/bin/env python3
"""CyberLab: snapshot des compteurs de la jail sshd, sans publier d'IP."""
import json
import os
import re
import subprocess
from datetime import datetime, timezone
from pathlib import Path

OUTPUT = Path('/var/lib/cyberlab/fail2ban.json')


def run(*args):
    return subprocess.run(
        ['/usr/bin/fail2ban-client', *args],
        capture_output=True, text=True, check=True, timeout=10
    ).stdout.strip()


def number(output, label):
    match = re.search(re.escape(label) + r':\s*(\d+)', output)
    if not match:
        raise ValueError(f'Indicateur absent: {label}')
    return int(match.group(1))


def main():
    status = run('status', 'sshd')
    payload = {
        'jail': 'sshd',
        'collected_at': datetime.now(timezone.utc).isoformat(),
        'currently_failed': number(status, 'Currently failed'),
        'total_failed': number(status, 'Total failed'),
        'currently_banned': number(status, 'Currently banned'),
        'total_banned': number(status, 'Total banned'),
        'maxretry': int(run('get', 'sshd', 'maxretry')),
        'findtime': int(run('get', 'sshd', 'findtime')),
        'bantime': int(run('get', 'sshd', 'bantime')),
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temp = OUTPUT.with_suffix('.tmp')
    temp.write_text(json.dumps(payload, indent=2), encoding='utf-8')
    os.chmod(temp, 0o644)
    os.replace(temp, OUTPUT)
    print('Statistiques Fail2ban collectées.')


if __name__ == '__main__':
    main()
