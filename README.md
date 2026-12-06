# Bíblia Traduzida — Computador Linux

A Bíblia inteira, traduzida do inglês para o português do Brasil com palavras do dia a dia, no seu computador.

## [🐧 Baixar para Linux](https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux/releases/latest/download/BibliaTraduzida-Linux.tar.gz)

**Grátis • Sem anúncios • Funciona sem internet • Não pede senha**

---

## Usar em 3 passos (Ubuntu 24.04 ou mais novo)

1. Clique em **🐧 Baixar para Linux** acima. O arquivo `BibliaTraduzida-Linux.tar.gz` é baixado.
2. Na pasta *Downloads*, clique com o botão direito no arquivo → **Extrair aqui**.
3. Abra a pasta `BibliaTraduzida` e dê **dois cliques** em **`biblia-traduzida`** (se perguntar, escolha **Executar**).

**Para pôr no menu de aplicativos (sem senha):** clique com o botão direito em `instalar-menu.sh` → **Executar como programa**. Depois procure "Bíblia Traduzida" no menu.

### Se não abrir

O Linux pode bloquear um programa baixado da internet. É um cuidado padrão, não quer dizer que o programa tenha problema.

* Se disser que o arquivo não é executável, abra o Terminal dentro da pasta e rode (uma vez só):
  ```
  chmod +x biblia-traduzida instalar-menu.sh desinstalar.sh
  ```
* Se ainda não abrir, falta uma peça do sistema. No Terminal (uma vez só):
  ```
  sudo apt install -y libwebkit2gtk-4.1-0
  ```

**Para remover do menu e do computador**, no Terminal:

```
~/.local/share/biblia-traduzida-app/desinstalar.sh
```

**Envie para quem precisa:** copie este link:

```
https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux/releases/latest/download/BibliaTraduzida-Linux.tar.gz
```

---

## O que o programa faz

* Os 66 livros da Bíblia Traduzida, do inglês (WEB, domínio público) para o português do Brasil, com ajuda de IA.
* Clique no ícone da Bíblia (ou no título) no topo para voltar ao início, a lista dos livros.
* Antigo e Novo Testamento, livros, capítulos e versículos. Botões **Anterior** e **Próximo**, ou as setas do teclado.
* Letra maior ou menor (**A−** e **A+**, ou `Ctrl` `+` e `Ctrl` `−`).
* **Copiar** e **Enviar** o capítulo ou só os versículos marcados (clique no versículo para marcar). O texto é copiado para colar no WhatsApp.
* 4 cores (Padrão, Azul, Vinho, Verde) e modo claro ou escuro.
* Lembra o último capítulo lido.
* Grátis, sem anúncios, sem cadastro e sem coleta de dados. Funciona sem internet.

## É seguro?

Sim. O projeto é gratuito, sem fins lucrativos e de código aberto: tudo o que está dentro do programa está nesta página, para qualquer pessoa conferir. Ele não pede senha e só usa a internet se você clicar num link do **Sobre** (site ou GitHub), que abre no navegador.

## Links

* Site do projeto: [biblialivre.app.br/biblia-traduzida](https://www.biblialivre.app.br/biblia-traduzida/)
* Bíblia Traduzida para celular Android: [biblia-traduzida-celular-android-apk](https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk)
* Bíblia Traduzida para computador Windows: [biblia-traduzida-windows-app](https://github.com/RomuloCSR/biblia-traduzida-windows-app)
* Versões anteriores: aba [Releases](https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux/releases)

Achou um erro? Avise somente pelo GitHub, na aba **Issues**.
Doação espontânea para a obra via PIX: `21980934118`

---

## Para o desenvolvedor

Tudo o que o programa precisa está neste repositório. Nada lê pastas de fora.

| Pasta / arquivo | O que é |
|---|---|
| `ui/` | A tela (HTML, CSS e JavaScript). `ui/dados/biblia.js` é gerado, não edite à mão |
| `texto/json/` | Os 66 livros (fonte do `biblia.js`) |
| `linux/src/app_linux.c` | Janela do Linux (GTK 3 + WebKitGTK 4.1) |
| `linux/compilar.sh` / `empacotar.sh` | Geram o programa `biblia-traduzida` e o `.tar.gz` |
| `linux/instalar-menu.sh` / `desinstalar.sh` | Vão dentro do pacote: põem e tiram do menu |
| `linux/testar-wslg.sh` | Abre o programa do pacote no WSLg e tira o print de cada tela |
| `ferramentas/gerar_dados.py` / `conferir_dados.py` | Gera e confere o `biblia.js` com os 66 JSON |
| `ferramentas/gerar-icones.ps1` | `linux/biblia-traduzida.png` a partir de `ui/imagens/icone.png` |
| `ferramentas/testes.ps1` | Teste do Copiar e do "lembrar", palavras proibidas |

Montar e conferir (PowerShell, na pasta deste repositório; precisa do WSL Ubuntu com
`sudo apt install -y build-essential pkg-config libwebkit2gtk-4.1-dev`):

```
wsl -e sh -c "python3 -B ferramentas/gerar_dados.py && python3 -B ferramentas/conferir_dados.py"
wsl -e bash linux/empacotar.sh
wsl -e bash linux/testar-wslg.sh
powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
```

O conferidor tem que dizer `RESULTADO: OK, iguais`. O pacote sai em `release-1.1\BibliaTraduzida-Linux.tar.gz` (fora do git).
O programa guarda o último capítulo em `~/.local/share/biblia-traduzida`. Versão 1.1.

Licença: [CC0 1.0](LICENSE) (domínio público).
