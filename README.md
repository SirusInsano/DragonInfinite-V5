# DragonInfinite V5

Aplicativo desktop para Windows com agente de IA, motor local e interface propria.

Este repositorio distribui **apenas os pacotes de instalacao**. O codigo-fonte
nao e publicado aqui.

---

## Baixar

Va em **[Releases](../../releases/latest)** e pegue o arquivo mais recente:

```
DragonInfinite-V5-Setup.exe
```

Ou baixe direto pela linha de comando:

```powershell
gh release download --repo SirusInsano/DragonInfinite-V5 --pattern "DragonInfinite-V5-Setup.exe"
```

> O instalador nao e publicado como asset por enquanto (o arquivo e grande para o
> limite de upload por navegador da release). Pegue o `DragonInfinite-V5-Setup.exe`
> diretamente neste diretorio/release interno ou com quem distribuiu o build.

---

## Instalar

1. Baixe o `DragonInfinite-V5-Setup.exe`
2. Execute o instalador
3. Siga o assistente (escolha a pasta e se quer atalho na area de trabalho)
4. Abra pelo atalho **DragonInfinite V5** no Menu Iniciar

O app fica instalado em:

```
%LOCALAPPDATA%\DragonInfinite V5
```

O desinstalador fica no Menu Iniciar (DragonInfinite V5 > Desinstalar) e tambem
em Configuracoes > Aplicativos.

---

## Requisitos

- Windows 10/11 64-bit
- WebView2 Runtime (o Windows 11 ja vem com ele). Se a janela do app nao abrir,
  instale: <https://go.microsoft.com/fwlink/p/?LinkId=2124703>
- Cerca de 650 MB livres em disco

O instalador verifica o WebView2 antes e avisa caso esteja faltando.

---

## Verificar o download

Depois de baixar, confira o SHA-256 do instalador:

```powershell
Get-FileHash .\DragonInfinite-V5-Setup.exe -Algorithm SHA256
```

Compare com o valor publicado em `DragonInfinite-V5-Setup.exe.sha256` nesta pasta.

---

## Performance (PC fraco / 4GB RAM / HDD)

O repo agora inclui uma pasta `perf/` com launchers e tuning para rodar o Dragon com menos pressao de RAM/CPU/disco.

Arquivos:

- `perf/dragon.cmd` - launcher balanced (padrao, recomendado)
- `perf/dragon-lowmem.cmd` - modo baixo consumo (heap menor)
- `perf/dragon-maxperf.cmd` - modo com mais folga de heap
- `perf/optimize-dragon-v5.ps1` - aplica tuning no Windows (env vars de usuario + limpeza de cache segura)
- `perf/dragon.performance.opencode.jsonc` - overlay de config com `formatter/lsp/file watcher` desligados

### Uso rapido

Copie a pasta `perf/` para o diretorio onde esta o seu `dragon.cmd` (ou onde voce instalou o Dragon) e execute:

```powershell
# modo recomendado
.\perf\dragon.cmd

# pouca RAM
.\perf\dragon-lowmem.cmd

# aplicar tuning no Windows (uma vez; abre nova sessao depois)
powershell -ExecutionPolicy Bypass -File .\perf\optimize-dragon-v5.ps1
```

O launcher seta, por sessao (sem envenenar o sistema inteiro):

- `NODE_OPTIONS` com `--max-old-space-size` por modo + GC agressivo
- `UV_THREADPOOL_SIZE` reduzido (menos threads em CPU de 2 nucleos)
- `OPENCODE_DISABLE_FILETIME_CHECK/EXPERIMENTAL_FILEWATCHER/EXPERIMENTAL_ICON_DISCOVERY`
- XDG/cache/tmp/log apontando para `%APPDATA%\DragonInfiniteV5\xdg`
- usa o engine local em `%LOCALAPPDATA%\DragonInfinite V5\engine\opencode-cli.exe`

### O que NAO entra aqui

Os mods de codigo-fonte do core Electron/Node (cache/router/hardware/metrics/providers) nao sao aplicaveis ao Dragon porque o Dragon e um binario Rust/Tauri. Esta pasta `perf/` e a parte portavel que melhora o runtime real do Dragon.
