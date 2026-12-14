# VexMenu 🇧🇷

Mod menu em português brasileiro para o **modo história offline de GTA VI**. Desenvolvido por **Vex** a partir do [Kerosene](https://github.com/ACDevkit/Kerosene), de **ACDevkit e colaboradores**.

**[Baixar a 0.11.4-alpha para Vodka](https://github.com/Vex-br/VexMenu/releases/download/v0.11.4-alpha/VexMenu-0.11.4-alpha-vodka.zip)** · [Notas da versão](https://github.com/Vex-br/VexMenu/releases/tag/v0.11.4-alpha) · [Instalação e backup](release/INSTALL-vodka.md)

## Da 0.11.0 à 0.11.4-alpha

| Recurso | O que mudou |
| --- | --- |
| Oficina | Consulte as peças por modelo, ajuste rodas e pneus e restaure as peças alteradas pelo menu. |
| Veículos salvos | Guarde pintura, rodas, pneus e peças. Comece com 10 espaços e amplie até 200. |
| Gerador | Pressione **→** sobre um veículo para ver as versões disponíveis. |
| Direção | Ajuste a força de frenagem de 2× a 10× ou escolha a parada instantânea. |
| Pesquisa | Busque com ou sem acentos. Experimente `onibus` e `policia` no gerador. |
| Estabilidade | Menos consultas ao guarda-roupa em segundo plano e correções na troca de protagonista e na reconexão de controles. |

A oficina integra o trabalho do [Kerosene 0.11.1-alpha](https://github.com/ACDevkit/Kerosene/releases/tag/v0.11.1-alpha). O pacote inclui **ViceHook 0.3.4**. Alguns nomes de peças, modelos e locais ainda aparecem no idioma original.

## Conheça o menu

![VexMenu 0.11.0 em PT-BR mostrando a tela Visuais do personagem](docs/images/vexmenu-0.11.0-vodka.png)

*Visuais do personagem na versão 0.11.0.*

- **Personagem e roupas.** Aplique visuais, restaure a aparência original e salve trajes. O guarda-roupa inclui peças extras e visuais de personagem.
- **Veículos.** Direção automática até o marcador ou um ponto de interesse, ajuste de aderência, salto, sirene, pintura e nitro.
- **Controles.** Atalhos por ação, combinações no teclado e no controle e opção para lembrar preferências entre sessões.
- **Temas brasileiros.** Verde Brasil, Verde Brasil Mosaico, Azulejo e Ipê, além de Midnight Gold. Em **Mundo → Hora e clima**, experimente **Fim de tarde**, **Chuva de verão** ou **Noite limpa**.

## Ports e compatibilidade

A versão usa a build **Xbox Series 1.0.2.1** de GTA VI para PC via port. A tabela mostra o estado no VexMenu. Os atalhos são os padrões e podem variar se você já tiver configurado outro.

| Port | Tecla do menu | Estado no VexMenu |
| --- | --- | --- |
| **Vodka** | **F4** | Testado em jogo com a 0.11.4-alpha. |
| **LARP (CNF)** | **F4** | O VexMenu 0.10.5-alpha rodou no LARP 1.3.1-rc.2. A 0.11.4-alpha ainda precisa de teste nesse port. |
| **GIMZZY, larp-amd, LarpCity, MiniXS e bandaid** | **F4** | Suporte documentado na base Kerosene 0.11.0-alpha. Aguardam validação desta edição. |
| **Nerr** | **F5** | Suporte documentado na base Kerosene 0.11.0-alpha. Aguarda validação desta edição. |
| **VIctory, foxhound e Ocean Drive** | **F7** | Suporte documentado na base Kerosene 0.11.0-alpha. Aguardam validação desta edição. |
| **darner** | **F6** | Suporte documentado na base Kerosene 0.11.0-alpha. Aguarda validação desta edição. |

[Compatibilidade e atalhos no README oficial do Kerosene 0.11.0-alpha](https://github.com/ACDevkit/Kerosene/blob/v0.11.0-alpha/README.md)

## Instalação manual no Vodka

**Atualizando da 0.11.0?** Copie também os dois catálogos novos da oficina, `vehicle_parts.txt` e `vehicle_model_parts.txt`. Mantenha a `SDL3.dll` que acompanha o Vodka.

1. Feche o jogo e o Vodka. Extraia o ZIP `VexMenu-0.11.4-alpha-vodka.zip` em uma pasta separada e faça o backup descrito no guia.
2. Coloque `xinput1_4.dll` ao lado de `vodka.exe`. Copie `VexMenu.asi` e `ViceHook.dll` para `mods/` e mescle a pasta `mods/VexMenu/` com a instalação existente.
3. Abra o modo história e aperte **F4** ou **R1 + direcional esquerdo** no controle PlayStation.

O uso é no **modo história offline**. As opções **EXP** começam desligadas. O pacote é destinado ao Vodka. Consulte o [guia de instalação e rollback](release/INSTALL-vodka.md) para preservar seus dados e saber como voltar à versão anterior.

## Créditos e licença

- **Kerosene, de ACDevkit e colaboradores.** Projeto original e base das funcionalidades do VexMenu. O fork começou na versão **0.10.1-alpha** e agora integra as novidades do [Kerosene 0.11.1-alpha](https://github.com/ACDevkit/Kerosene/releases/tag/v0.11.1-alpha).
- **Vex.** Identidade do VexMenu, temas brasileiros, presets de hora e clima e revisão da localização em PT-BR.
- **Guilherme e colaboradores.** Tradução brasileira incorporada do Kerosene. [Contribuição original](https://github.com/ACDevkit/Kerosene/pull/73)
- **ViceHook e demais colaboradores.** Autores e contribuições detalhados nos [créditos de terceiros](release/THIRD-PARTY.txt).

Veja a [licença MIT](LICENSE) e o [histórico de versões](CHANGELOG.md).
