#!/usr/bin/env python3
"""Define (ou troca) a senha do Jupyter e guarda o acesso, cifrado, no portal.

A senha é pedida numa janela do macOS: não aparece na tela, no histórico nem no processo.
Na VPS fica só o hash argon2. Uso: python3 senha.py
"""
import os, subprocess, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, '../../Document-macos/sistemas/portal-sistemas/scripts'))
from acesso import SSH, URL_JUPYTER, guardar, pedir_nova  # noqa: E402

GERA = ('import sys;from jupyter_server.auth import passwd;print(passwd(sys.stdin.read()))')
senha = pedir_nova('Jupyter')
r = subprocess.run(SSH + [f'umask 022; docker run -i --rm --network none jupyter:1 python -c "{GERA}" > /opt/jupyter/config/senha.nova && grep -q ^argon2: /opt/jupyter/config/senha.nova && mv /opt/jupyter/config/senha.nova /opt/jupyter/config/senha'],
                   input=senha, capture_output=True, text=True, timeout=90)
if r.returncode:
    sys.exit('A VPS não aceitou. A senha não mudou.')
print('Senha definida.')
print('Acesso guardado no portal.' if guardar(URL_JUPYTER, 'Jupyter', 'só a senha', senha, URL_JUPYTER + '/login') else 'O portal falhou: guarde pela tela dele.')
subprocess.run([os.path.join(AQUI, 'deploy.sh'), '--so-subir'], check=True)
