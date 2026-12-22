# A senha (só o hash argon2) fica em /config/senha, gravada por senha.py. Sem ela, o servidor não abre.
import os, sys
c = get_config()  # noqa: F821
try:
    senha = open("/config/senha").read().strip()
except OSError:
    senha = ""
if not senha.startswith("argon2:"):
    sys.exit("Sem senha definida em /config/senha. O Jupyter não vai abrir.")
c.IdentityProvider.token = ""
c.PasswordIdentityProvider.hashed_password = senha
c.PasswordIdentityProvider.password_required = True
c.PasswordIdentityProvider.allow_password_change = False
c.IdentityProvider.cookie_options = {"SameSite": "Lax", "Secure": True}
c.ServerApp.root_dir = "/home/estevam/cadernos"
c.ServerApp.allow_remote_access = True
c.ServerApp.local_hostnames = [h for h in os.environ.get("ENDERECOS", "").split(",") if h]
c.ServerApp.trust_xheaders = True
c.ServerApp.allow_origin = ""
c.ServerApp.quit_button = False
# a VPS tem pouca memória: caderno parado há 1 hora é encerrado (o arquivo continua salvo)
c.MappingKernelManager.cull_idle_timeout = 3600
c.MappingKernelManager.cull_interval = 300
