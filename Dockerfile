FROM public.ecr.aws/docker/library/python:3.12-slim-bookworm
RUN pip install --no-cache-dir jupyterlab==4.* jupyterlab-language-pack-pt-BR numpy pandas matplotlib requests openpyxl sqlalchemy psycopg2-binary scikit-learn \
 && useradd -m -u 1000 estevam && mkdir -p /config /home/estevam/cadernos && chown -R estevam /home/estevam
COPY jupyter_server_config.py /usr/local/etc/jupyter/jupyter_server_config.py
COPY overrides.json /usr/local/share/jupyter/lab/settings/overrides.json
# os arquivos chegam do Mac só com leitura do dono
RUN chmod 644 /usr/local/etc/jupyter/jupyter_server_config.py /usr/local/share/jupyter/lab/settings/overrides.json
USER estevam
WORKDIR /home/estevam/cadernos
# configuração ilegível ou com erro: o servidor não abre
ENV TRAITLETS_APPLICATION_RAISE_CONFIG_FILE_ERROR=1 PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MPLCONFIGDIR=/tmp/mpl
EXPOSE 8888
CMD ["jupyter", "lab", "--no-browser", "--ip=0.0.0.0", "--port=8888"]
