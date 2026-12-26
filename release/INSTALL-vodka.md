# Instalação manual no Vodka

O VexMenu 0.15.0-alpha é uma versão de teste para o Vodka no modo história offline, na build Xbox Series 1.0.2.1. O pacote usa ViceHook 0.33.0.

1. Feche o jogo e o Vodka. Extraia o ZIP em uma pasta temporária e confira `SHA256SUMS.txt`.
2. Faça backup, fora da pasta do Vodka, dos arquivos `xinput1_4.dll`, `mods/VexMenu.asi`, `mods/ViceHook.dll`, `mods/ViceHook.ini` e da pasta `mods/VexMenu/`, quando existirem. Se houver outro carregador XInput, preserve a DLL e confirme a finalidade dela antes de trocar. Confira se já existe outro VexMenu ou ViceHook, inclusive com nome diferente. Retire as cópias antigas do caminho de carregamento antes de prosseguir. Use somente uma rota de carregamento para o ViceHook.
3. Copie `xinput1_4.dll` ao lado de `vodka.exe`. Copie `VexMenu.asi` e `ViceHook.dll` para `mods/`. Mescle `mods/VexMenu/` com a pasta de dados atual. A distribuição não carrega configurações ou trajes pessoais. Se você personalizou `banner.png`, um tema distribuído com o menu ou um catálogo, preserve sua cópia e aplique suas personalizações individualmente. Não extraia o pacote no diretório do jogo.
4. Abra o modo história e teste **F4** ou **R1 + direcional esquerdo**. Atalhos automáticos do Vodka incluem **F3** para gravação limpa, **F2** para Observador fantasma, **F11** para passar por objetos e **F12** para primeira pessoa. Preferências válidas continuam no arquivo anterior. Uma instalação sem perfil anterior usa as configurações iniciais.

## Atualização da 0.11.0

Mantenha a SDL3.dll do Vodka. Atualize a pasta de dados inteira, incluindo `vehicle_parts.txt`, `vehicle_model_parts.txt` e `locales/`. Copiar apenas o arquivo .asi pode deixar a oficina sem nomes ou peças.

O arquivo `SHA256SUMS.txt` da página da release verifica o ZIP. O arquivo de mesmo nome dentro do ZIP verifica os arquivos extraídos. Para conferir o ZIP no PowerShell, execute na pasta do download:

```powershell
Get-FileHash -Algorithm SHA256 .\VexMenu-0.15.0-alpha-vodka.zip
```

## Como voltar à versão anterior

Com o Vodka fechado, mova para fora da instalação os arquivos copiados do pacote. Restaure os arquivos e a pasta `mods/VexMenu/` a partir do backup feito antes do passo 3. Se o pacote criou uma pasta que não existia, mova somente os arquivos instalados pelo VexMenu. Preserve arquivos de outros mods. Use o backup de `ViceHook.ini` se tiver ajustado a tecla de recarga nele.


## Recursos da versão

- Com o menu aberto, use Ctrl+F para buscar opções em PT-BR. As listas dinâmicas entram no índice quando você abre as respectivas páginas.
- Pressione Tab sobre uma opção para adicionar aos Favoritos. Na página Favoritos, Enter leva à opção original e a seta direita remove o atalho.
- O gerador inclui imagens por modelo. Quando falta uma imagem, aparece a ilustração da categoria. Para usar a sua própria, salve um PNG com o identificador do modelo em `mods/VexMenu/vehicle_previews/`, como `comet7.png`.
- As listas de armas mostram imagens onde há correspondência com o catálogo. Os arquivos estão em `mods/VexMenu/weapon_previews/`.
- Use Page Up ou Page Down para pular 10 itens nas listas.
- O guarda-roupa usa uma câmera frontal. Se preferir a câmera normal, desligue Câmera do guarda-roupa na primeira opção da página.
- Em Oficina → Placas, escolha as opções oferecidas pelo modelo. Para definir texto livre ao gerar veículos, use Minha placa no gerador.
