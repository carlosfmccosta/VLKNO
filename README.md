# PFL TP2 - T16_G14

##  Identificação do jogo, grupo e contribuição 
Jogo - VLKNO <br>
Carlos Ferreira Marta Carreira da Costa (202205908) 50% <br>
Paulo Jorge Machado Coutinho (202205692) 50% <br>

## Instalação e Execução

Para jogar o jogo VLKNO é necessário fazer download de *PFL_TP2_T16_VLKNO_9.zip* e extrair os ficheiros presentes. Deverá depois ir para o diretório da pasta *src* e consultar o ficheiro game.pl pela interface do SICStus 4.9.0. O jogo começa com o predicado play/0 (? - play.)

## Descrição do jogo

As regras do jogo foram retiradas de um ficheiro chamado "VLKNO Rulebook" que se encontra no link fornecido do guião: [Link fornecido do Guião](https://boardgamegeek.com/boardgame/427638/vlkno). <br>
VLKNO é um jogo para duas pessoas, cada uma com dois peões posicionados nas diagonais opostas do tabuleiro. Os turnos variam entre os jogadores, sendo cada um composto por três passos: **Mover** um peão para um espaço permitido no tabuleiro; **Recolher** uma pedra de uma das *stacks* com menos pedras; **Colocar** essa pedra numa _stack_.<br>
O jogo acaba quando um jogador não conseguir realizar um destes passos, sendo o vencedor o outro jogador.

## Considerações para extensões do jogo
No jogo clássico, o tamanho do tabuleiro é fixo em 5x5. A implementação atual permite diferentes tamanhos de tabuleiro, 3x3 e 7x7. Estes foram pensados caso os jogadores queiram um jogo mais rápido ou mais longo, respectivamente. Também foi implementado modos de jogo contra IA, adicionando uma nova dimensão ao VLKNO clássico.

## Lógica do jogo
### Representação da Configuração do Jogo
A configuração do jogo no VLKNO define os seguintes parâmetros:
- **Tipo de jogadores:** Especifica se os jogadores são humanos ou controlados por IA.
- **Tamanho do tabuleiro:** Determina as dimensões do tabuleiro.
- **Nível da dificuldade da IA:** Aplica-se apenas para jogadores controlados por IA e pode ser _random_ ou _greedy_.
  
O predicado **initial_state/2**, chamado pelo predicado **configure_game**, recebe esta configuração e utiliza-a para criar o estado inicial completo, que inclui: As informação dos jogadores; O tabuleiro inicial, já com as peças posicionadas; A definição do jogador que começa o jogo.
  
### Representação Interna do Estado do Jogo
O estado do jogo é representado como uma lista com três elementos principais:<br>
**GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)]**
- **players([Player1, Player2]):** Contém informações sobre os dois jogadores. Cada jogador é representado por **player(Cor, TipoJogador, NívelIA)**. **Cor**, pode ser _white_ ou _black_. **TipoJogador**, pode ser _human_ ou _computer_. **NívelIA**: Se o jogador for um computador, o nível de dificuldade pode ser _random_ ou _greedy_. Para jogadores humanos, este campo é _none_.
- **board(Board):** Representação do tabuleiro como uma lista de listas, onde cada célula do tabuleiro contém: **stone(count)**, que representa o número de pedras numa _stack_. **pawn(Cor, Count)**, que representa um peão de uma cor e a altura da pilha de pedras onde se encontra.
- **turn(CurrentPlayer):** Indica o jogador atual.

Exemplos de Estados do Jogo:
Tabuleiro 5x5, humano com as peças pretas _vs_ computador, de nível _random_, com as peças brancas.
1. Estado Inicial:

![](Picture1.png)

![](Picture2.png)

2. Estado Intermédio:

![](Picture3.png)

![](Picture4.png)

3. Estado Final:

![](Picture5.png)

![](Picture6.png)

### Representação dos movimentos

Para representar um movimento internamente, é necessário saber a **posição de origem e destino** e o **estado atual do Tabuleiro e do Jogador**. <br>
O movimento é representado no seguinte formato:
**move(SR, SC, DR, DC, Stones)**:
- **SR**,**SC**: Representam as coordenadas (linha e coluna) da origem do peão.
- **DR**, **DC**: Representam as coordenadas (linha e coluna) do destino do peão.
- **Stones**: Representa altura da pilha de pedras na célula de origem do peão antes do movimento.

O predicado **move/3** é responsável por executar o movimento do peão no tabuleiro, atualizando o estado do jogo. 
**move(GameState, move(SR, SC, DR, DC, _Stones), NewGameState).**:
- **GameState**: Representa o estado atual do jogo, incluindo jogadores, tabuleiro e turno.
- **Move**: Representa o movimento do peão, com as coordenadas de origem e destino.
- **NewGameState**: Representa o estado atualizado do jogo após a execução do movimento.
  
Passos do Predicado **move/3**:
1. **Identifica o peão e o seu destino:** O peão na posição de origem (SR, SC) é recuperado; A célula de destino (DR, DC) é validada para garantir que existem pedras na _stack_.

2. **Atualiza o tabuleiro:** Substitui a célula de origem por uma pedra com o número de pedras do peão removido; Substitui a célula de destino pelo peão movido, que adquire a altura da _stack_ de pedras da célula destino.

### Interação do User
O sistema de menu permite ao jogador configurar o tipo de jogo, escolhendo diferentes opções como:
- Escolher o tipo de jogadores (Humanos ou Computadores).
- Definir o tamanho do tabuleiro (3x3, 5x5, 7x7).
- Selecionar o nível de dificuldade da IA (caso escolha o computador).
  
A navegação pelo menu é feito com prompts no terminal, onde o jogador inserve valores válidos para configurar o jogo antes de começar. <br>
Durante o jogo, as interações com o jogador ocorrem através de prompts de entrada, que solicitam as ações necessárias. Os jogadores humanos são guiados passo a passo para realizar os movimentos dos peôes:

- **Seleção do Peão:** É pedido o índice do peão a ser movido. O índice é convertido para coordenadas internas do tabuleiro para validação.
- **Validação da Seleção:** Verifica-se se a célula contém um peão e se esse peão pertence ao jogador atual.
- **Movimentos Válidos:** Após validar o peão, são apresentados os possíveis movimentos para aquele peão.
- **Seleção do Destino:** O jogador escreve o índice da célula de destino. Verifica-se se o destino faz parte dos movimentos válidos.
- **Execução do Movimento:** O sistema atualiza o estado do jogo após um movimento válido.

Quanto à manipulação de pedras, os jogadores humanos são mais uma vez guiados de forma semelhante:

- **Seleção da Pilha:** É pedido o índice da pilha cuja pedra será removida. O índice é convertido para coordenadas internas do tabuleiro para validação.
- **Validação da Seleção:** Verifica-se se a célula pertence ao conjunto das menores pilhas com pelo menos uma pedra e se não contém um peão nem é a origem ou o destino do peão movido neste turno.
- **Remoção da Pedra:** A pedra selecionada é removida.
- **Destinos Válidos:** Após remover a pedra, são apresentadas as possíveis pilhas para a colocar. Estas são as pilhas com pelo menos uma pedra e que não contêm um peão nem são a origem ou o destino do peão movido neste turno.
- **Seleção do Destino:** O jogador escreve o índice da célula de destino. Verifica-se se o destino faz parte dos destinos válidos.
- **Colocação da pedra:** O sistema atualiza o estado do jogo, incluindo o movimento do peão e a manipulação de pedras.

## Conclusões
O jogo foi implementado podendo ser jogado em modo Humano/Humano, Humano/Computador, Computador/Humano, Computador/Computador, tendo o computador duas dificuldades possíveis à escolha do utilizador. Este também pode escolher entre três tamanho de tabuleiros diferente. <br>
Da forma que interpretámos as regras, um jogador consegue retirar uma pedra e colocá-la na mesma _stack_ se esta _stack_ tiver mais que uma pedra. Isto causa em algumas ocasiões um estado de jogo que não acaba, pois os peões são obrigados a seguir um certo caminho de movimento e estão sempre a retirar e a adicionar uma pedra a uma _stack_ à qual não conseguem chegar.
## Bibliografia
