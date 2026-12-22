"""Repasse TCP entre o Traefik (rede easypanel) e o Jupyter (rede própria). Nada mais passa por aqui."""
import asyncio


async def copiar(r, w):
    try:
        while dados := await r.read(65536):
            w.write(dados)
            await w.drain()
    except OSError:
        pass
    finally:
        w.close()


async def atender(r, w):
    try:
        r2, w2 = await asyncio.wait_for(asyncio.open_connection("jupyter", 8888), 5)
    except (OSError, asyncio.TimeoutError):
        return w.close()
    await asyncio.gather(copiar(r, w2), copiar(r2, w), return_exceptions=True)


async def main():
    async with await asyncio.start_server(atender, "0.0.0.0", 8888) as s:
        await s.serve_forever()

asyncio.run(main())
