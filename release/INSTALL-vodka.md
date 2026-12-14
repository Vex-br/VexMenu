# Instalação manual no Vodka

O VexMenu 0.11.4-alpha foi compilado para a build Xbox Series 1.0.2.1, com ViceHook 0.3.4. Esta versão foi testada em jogo no Vodka, no modo história offline.

1. Feche o jogo e o Vodka. Extraia o ZIP em uma pasta temporária e confira `SHA256SUMS.txt`.
2. Faça backup, fora da pasta do Vodka, dos arquivos `xinput1_4.dll`, `mods/VexMenu.asi`, `mods/ViceHook.dll`, `mods/ViceHook.ini` e da pasta `mods/VexMenu/`, quando existirem. Se houver outro carregador XInput, preserve a DLL e confirme a finalidade dela antes de trocar. Confira se já existe outro VexMenu ou ViceHook, inclusive com nome diferente. Retire as cópias antigas do caminho de carregamento antes de prosseguir. Use somente uma rota de carregamento para o ViceHook.
3. Copie `xinput1_4.dll` ao lado de `vodka.exe`. Copie `VexMenu.asi` e `ViceHook.dll` para `mods/`. Mescle `mods/VexMenu/` com a pasta de dados atual. A distribuição não carrega configurações ou trajes pessoais. Se você personalizou `banner.png`, um tema distribuído com o menu ou um catálogo, preserve sua cópia e aplique suas personalizações individualmente. Não extraia o pacote no diretório do jogo.
4. Abra o modo história e teste **F4** ou **R1 + direcional esquerdo**. Atalhos automáticos do Vodka incluem **F3** para gravação limpa, **F2** para Observador fantasma, **F11** para passar por objetos e **F12** para primeira pessoa. Preferências válidas continuam no arquivo anterior. Uma instalação sem perfil anterior usa as configurações iniciais.

## Atualização da 0.11.0

Mantenha a SDL3.dll do Vodka. Atualize a pasta de dados inteira, incluindo `vehicle_parts.txt`, `vehicle_model_parts.txt` e `locales/`. Copiar apenas o arquivo .asi pode deixar a oficina sem nomes ou peças.

O arquivo `SHA256SUMS.txt` da página da release verifica o ZIP. O arquivo de mesmo nome dentro do ZIP verifica os arquivos extraídos. Para conferir o ZIP no PowerShell, execute na pasta do download:

```powershell
Get-FileHash -Algorithm SHA256 .\VexMenu-0.11.4-alpha-vodka.zip
```

## Como voltar à versão anterior

Com o Vodka fechado, mova para fora da instalação os arquivos copiados do pacote. Restaure os arquivos e a pasta `mods/VexMenu/` a partir do backup feito antes do passo 3. Se o pacote criou uma pasta que não existia, mova somente os arquivos instalados pelo VexMenu. Preserve arquivos de outros mods. Use o backup de `ViceHook.ini` se tiver ajustado a tecla de recarga nele.
