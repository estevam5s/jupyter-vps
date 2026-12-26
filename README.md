# Jupyter na VPS

JupyterLab em português, em https://jupyter.77-216-203-35.sslip.io, num contêiner sem root e em rede isolada (700 MB, 1 CPU).

- Publicar: `./deploy.sh` (`--so-subir` recria sem montar)
- Trocar a senha: `python3 senha.py` (abre uma janela do macOS; a senha não fica aqui)
- Cadernos: `/opt/jupyter/cadernos` na VPS. Caderno parado por 1 hora é encerrado.
