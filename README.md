# VexMenu 🇧🇷

Mod menu em português brasileiro para o **modo história offline de GTA VI**. Desenvolvido por **Vex** a partir do [Kerosene](https://github.com/ACDevkit/Kerosene), de **ACDevkit e colaboradores**.

**[Baixar a 0.15.0-alpha para Vodka](https://github.com/Vex-br/VexMenu/releases/download/v0.15.0-alpha/VexMenu-0.15.0-alpha-vodka.zip)** · [Notas da versão](https://github.com/Vex-br/VexMenu/releases/tag/v0.15.0-alpha) · [Instalação e backup](release/INSTALL-vodka.md)

O VexMenu herda do [Kerosene 0.15.0-alpha](https://github.com/ACDevkit/Kerosene/blob/v0.15.0-alpha/README.md) o suporte a **Vodka, LarpCity, MiniXS, larp-amd e GIMZZY**. Nos cinco ports, a tecla padrão para abrir o menu é **F4**. [Confira a compatibilidade por port](#ports-e-compatibilidade).

## Novidades da 0.15.0-alpha

- **Interiores trancados (experimental).** Em **Mundo → Abrir interiores trancados**, aproxime-se até 4 m de uma porta com dobradiças. Cada acionamento tenta abrir uma porta. Em portas duplas, use o comando novamente para a outra folha. O recurso depende dos interiores carregados pelo jogo. Evite usar em missões.
- **Editor de cenário e personagem.** Posicione objetos, ajuste a câmera, personalize o corpo e recupere a aparência do protagonista.
- **Veículos e Rádio Vex.** Ajuste a dirigibilidade por modelo, digite um texto de placa ao criar um veículo e ouça seus arquivos locais.
- **Temas e complementos.** Personalize cores, fontes e efeitos no Estúdio de temas. A oficina permite instalar temas e complementos. Instale apenas complementos de confiança, pois eles executam código no jogo.
- **PT-BR e estabilidade.** Revisamos 1.016 entradas e corrigimos a identificação de serviços e pastas de complementos. Também reforçamos a validação de prévias e texturas.

Esta versão integra o [Kerosene 0.15.0-alpha, de ACDevkit e colaboradores](https://github.com/ACDevkit/Kerosene/releases/tag/v0.15.0-alpha), e inclui o ViceHook 0.33.0.

## Recursos mantidos da 0.12.0-alpha

- **Prévias.** O gerador inclui imagens para **283 modelos de veículos** e **162 entradas de armas**. As imagens carregam ao parar sobre a opção.
- **Favoritos e busca global.** Pressione **Tab** sobre uma opção para fixá-la. Use **Ctrl+F** com o menu aberto para buscar pelo nome em português, com ou sem acentos.
- **Listas longas.** Use **Page Up / Page Down** para voltar ou avançar 10 itens.
- **Guarda-roupa e oficina.** A câmera frontal facilita ver a roupa. A seção **Placas** reúne os textos e estilos oferecidos pelo catálogo do veículo.

O ZIP inclui as prévias e começa com os padrões do VexMenu em instalações novas. Consulte a [tabela de compatibilidade](#ports-e-compatibilidade) para ver o estado dos testes por port.

## Da 0.11.0 à 0.11.4-alpha

| Recurso | O que mudou |
| --- | --- |
| Oficina | Consulte as peças por modelo, ajuste rodas e pneus e restaure as peças alteradas pelo menu. |
| Veículos salvos | Guarde pintura, rodas, pneus e peças. Comece com 10 espaços e amplie até 200. |
| Gerador | Pressione **→** sobre um veículo para ver as versões disponíveis. |
| Direção | Ajuste a força de frenagem de 2× a 10× ou escolha a parada instantânea. |
| Pesquisa | Busque com ou sem acentos. Experimente `onibus` e `policia` no gerador. |
| Estabilidade | Menos consultas ao guarda-roupa em segundo plano e correções na troca de protagonista e na reconexão de controles. |

Alguns nomes de peças, modelos e locais ainda aparecem no idioma original.

## Conheça o menu

![VexMenu 0.11.0 em PT-BR mostrando a tela Visuais do personagem](docs/images/vexmenu-0.11.0-vodka.png)

*Visuais do personagem na versão 0.11.0.*

- **Personagem e roupas.** Aplique visuais, restaure a aparência original e salve trajes. O guarda-roupa inclui peças extras e visuais de personagem.
- **Veículos.** Direção automática até o marcador ou um ponto de interesse, ajuste de aderência, salto, sirene, pintura e nitro.
- **Controles.** Atalhos por ação, combinações no teclado e no controle e opção para lembrar preferências entre sessões.
- **Temas brasileiros.** Verde Brasil, Verde Brasil Mosaico, Azulejo e Ipê, além de Midnight Gold. Em **Mundo → Hora e clima**, experimente **Fim de tarde**, **Chuva de verão** ou **Noite limpa**.

## Ports e compatibilidade

**Build do jogo:** GTA VI Xbox Series 1.0.2.1 · **Modo história offline**

> A versão **0.15.0-alpha** foi testada em jogo no **Vodka**. A validação desta versão no LarpCity, MiniXS, larp-amd e GIMZZY ainda está pendente. O ZIP disponível segue a estrutura de pastas do Vodka. Os demais ports podem exigir caminhos de instalação diferentes.

| Port | Tecla padrão | Estado da validação no VexMenu |
| --- | --- | --- |
| **Vodka** | **F4** | Versão 0.15.0-alpha testada em jogo no Vodka 0.5.5. |
| **LarpCity** | **F4** | Suporte herdado do Kerosene. Teste em jogo pendente. |
| **MiniXS** | **F4** | Suporte herdado do Kerosene. Teste em jogo pendente. |
| **larp-amd** | **F4** | Suporte herdado do Kerosene. Teste em jogo pendente. |
| **GIMZZY** | **F4** | Suporte herdado do Kerosene. Teste em jogo pendente. |
| **LARP (CNF)** | **F4** | Testado com o VexMenu 0.10.5-alpha no LARP 1.3.1-rc.2. Teste da versão atual pendente. |
| **bandaid** | **F4** | Suporte herdado. Teste em jogo pendente. |
| **Nerr** | **F5** | Suporte herdado. Teste em jogo pendente. |
| **VIctory, foxhound e Ocean Drive** | **F7** | Suporte herdado. Teste em jogo pendente. |
| **darner** | **F6** | Suporte herdado. Teste em jogo pendente. |

Se você testou outro port, [conte como foi](https://github.com/Vex-br/VexMenu/issues). Informe a versão do port, a versão do VexMenu e se conseguiu abrir o menu e usar os controles.

## Instalação manual no Vodka

**Atualizando de uma versão anterior?** Copie também os dois catálogos novos da oficina, `vehicle_parts.txt` e `vehicle_model_parts.txt`. Mantenha a `SDL3.dll` que acompanha o Vodka.

1. Feche o jogo e o Vodka. Extraia o ZIP `VexMenu-0.15.0-alpha-vodka.zip` em uma pasta separada e faça o backup descrito no guia.
2. Coloque `xinput1_4.dll` ao lado de `vodka.exe`. Copie `VexMenu.asi` e `ViceHook.dll` para `mods/` e mescle a pasta `mods/VexMenu/` com a instalação existente.
3. Abra o modo história e aperte **F4** ou **R1 + direcional esquerdo** no controle PlayStation.

O uso é no **modo história offline**. As opções **EXP** começam desligadas. O pacote é destinado ao Vodka. Consulte o [guia de instalação e rollback](release/INSTALL-vodka.md) para preservar seus dados e saber como voltar à versão anterior.

## Créditos e licença

- **Kerosene, de ACDevkit e colaboradores.** Projeto original e base das funcionalidades do VexMenu. O fork começou na versão **0.10.1-alpha** e agora integra as novidades do [Kerosene 0.15.0-alpha](https://github.com/ACDevkit/Kerosene/releases/tag/v0.15.0-alpha).
- **Vex.** Identidade do VexMenu, temas brasileiros, presets de hora e clima e revisão da localização em PT-BR.
- **Guilherme e colaboradores.** Tradução brasileira incorporada do Kerosene. [Contribuição original](https://github.com/ACDevkit/Kerosene/pull/73)
- **Imagens das prévias.** Créditos a NovoLokoLabs e aos criadores originais dos cartões do Menyoo DX12, além do GTABase pelas imagens complementares. As fontes estão na pasta de prévias do ZIP.
- **ViceHook e demais colaboradores.** Autores e contribuições detalhados nos [créditos de terceiros](release/THIRD-PARTY.txt).

Veja a [licença MIT](LICENSE) e o [histórico de versões](CHANGELOG.md).
