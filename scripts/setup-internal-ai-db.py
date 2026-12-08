"""Provision SELECT-only internal AI identities in the local Oracle Docker PDB.

Passwords are generated into ignored .env, passed to sqlplus over stdin, never printed.
Business rows and the existing application accounts are not changed.
"""
from pathlib import Path
import re
import secrets
import subprocess
import sys


def main():
    root = Path(__file__).resolve().parents[1]
    env_path = root / '.env'
    original = env_path.read_text(encoding='utf-8-sig') if env_path.exists() else ''
    values = {}
    for line in original.splitlines():
        if '=' in line and not line.lstrip().startswith('#'):
            key, value = line.split('=', 1)
            values[key.strip()] = value.strip()
    additions = []
    for portal in ('SALES', 'CONSULT', 'WAREHOUSE', 'ADMIN'):
        key = 'AI_DB_PWD_' + portal
        if not values.get(key):
            values[key] = 'Ai_' + secrets.token_hex(20)
            if key in original:
                original = re.sub(r'^' + key + r'=.*$', key + '=' + values[key], original, flags=re.M)
            else:
                additions.append(key + '=' + values[key])
        if not re.fullmatch(r'[A-Za-z0-9_]{12,100}', values[key]):
            raise RuntimeError('AI DB passwords must contain 12–100 ASCII letters, digits or underscores.')
    # Save before provisioning so a retry reuses exactly the same credentials.
    if additions:
        original = original.rstrip() + '\n\n# SELECT-only internal AI connections\n' + '\n'.join(additions) + '\n'
    env_path.write_text(original, encoding='utf-8')
    source = (root / 'db/01_khoi_tao/04_bao_mat_ung_dung/04_ai_noi_bo_chi_doc.sql').read_text(encoding='utf-8')
    defines = '\n'.join('DEFINE AI_PWD_' + p + ' = ' + values['AI_DB_PWD_' + p]
                        for p in ('SALES', 'CONSULT', 'WAREHOUSE', 'ADMIN'))
    sql = ('SET ECHO OFF\nSET VERIFY OFF\nWHENEVER SQLERROR EXIT SQL.SQLCODE\n'
           'ALTER SESSION SET CONTAINER=LAPTOP;\n' + defines + '\n' + source + '\nEXIT\n')
    result = subprocess.run(['docker', 'exec', '-i', 'oracle26ai', 'sqlplus', '-s', '/', 'as', 'sysdba'],
                            input=sql, text=True, encoding='utf-8', capture_output=True)
    if result.returncode or re.search(r'ORA-\d+|SP2-\d+', result.stdout + result.stderr):
        codes = sorted(set(re.findall(r'(?:ORA|SP2)-\d+', result.stdout + result.stderr)))
        raise RuntimeError('Oracle setup failed: ' + ', '.join(codes) + '. Credentials were not printed; inspect the view definitions.')
    print('SELECT-only AI users and views ready. Passwords saved in .env; OpenRouter key preserved.')


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(1)
