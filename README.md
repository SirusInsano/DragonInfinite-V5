# DragonInfinite V5

Aplicativo desktop para Windows com agente de IA, motor local e interface própria.

Este repositório distribui **apenas os pacotes de instalação**. O código-fonte
não é publicado aqui.

---

## Baixar

Vá em **[Releases](../../releases/latest)** e pegue o arquivo mais recente:

```
DragonInfinite-V5-Setup.exe
```

Ou baixe direto pela linha de comando:

```powershell
gh release download --repo SirusInsano/DragonInfinite-V5 --pattern "*.exe"
```

---

## Instalar

1. Copie o `DragonInfinite-V5-Setup.exe` para uma pasta sua (Downloads serve).
   Não rode de dentro de um ZIP ou de um app de mensagens.
2. Dê duplo clique.
3. O Windows vai mostrar **"O Windows protegeu o seu PC"** — isso é o SmartScreen,
   que aparece para qualquer programa sem assinatura digital paga. Clique em
   **Mais informações → Executar assim mesmo**.
4. Espere a barra de progresso. Instala **por usuário**, sem pedir senha de
   administrador.

No fim, o aplicativo abre sozinho.

### Onde as coisas ficam

| O quê | Caminho |
|---|---|
| Programa | `%LOCALAPPDATA%\Programs\DragonInfinite V5` |
| Atalhos | Área de Trabalho e Menu Iniciar |
| Dados do motor | `%LOCALAPPDATA%\DragonInfinite V5` |
| Configurações e sessões | `%APPDATA%\ai.larpcode.desktop.dev` |

### Requisitos

- Windows 10 ou 11, 64 bits
- Microsoft Edge WebView2 Runtime — já vem no Windows 11; no Windows 10 quase
  sempre. Se o programa instalar mas não abrir, é isso que falta:
  <https://go.microsoft.com/fwlink/p/?LinkId=2124703>
- Cerca de 650 MB livres em disco

O instalador verifica o WebView2 antes e avisa caso esteja faltando.

---

## Verificar o download

Cada release publica o SHA-256 do instalador. Para conferir no Windows, sem
instalar nada:

```powershell
certutil -hashfile DragonInfinite-V5-Setup.exe SHA256
```

Compare a saída com o hash da página da release. Se bater, o arquivo está
intacto e não foi alterado no caminho.

---

## Desinstalar

**Menu Iniciar → DragonInfinite V5 → Desinstalar**

Ou: **Configurações → Aplicativos → Aplicativos instalados → DragonInfinite V5**.

Remove programa, atalhos, registro e a entrada do `PATH`. Suas conversas e
configurações ficam preservadas.

---

## Aviso sobre antivírus

O executável não tem assinatura digital, e o instalador carrega o motor embutido
dentro do próprio `.exe` (é por isso que ele tem 328 MB). Essas duas
características, sozinhas, às vezes bastam para um antivírus heurístico marcar o
arquivo.

Se confia em quem te passou, adicione a exceção. Se não confia, **não instale** —
esse conselho vale para qualquer programa, assinado ou não.

---

## Opções do instalador

| Opção | Efeito |
|---|---|
| duplo clique | janela com barra de progresso |
| `/S` | silencioso |
| `/S /SEMABRIR` | silencioso, sem abrir o app no fim |
| `/DIR=D:\Caminho` | pasta de instalação alternativa |
