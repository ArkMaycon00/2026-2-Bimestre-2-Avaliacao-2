# Relato — Atividade 2.2: Problemas clássicos de concorrência

**Disciplina:** Sistemas Operacionais  
**Tecnologia:** TypeScript / Node.js  
**Equipe:** Luiz Rodrigues, Jadson De Medeiros e Arkângelo Maycon

## 1. Objetivo

O objetivo desta atividade foi implementar os quatro problemas clássicos de concorrência apresentados no repositório da disciplina: jantar dos filósofos, produtor e consumidor, leitores e escritores e barbeiro dorminhoco. A proposta é observar como tarefas que compartilham recursos precisam coordenar o acesso para evitar condições de corrida, inconsistência e bloqueios.

A implementação foi desenvolvida em TypeScript, com tipagem estrita, separação por módulos e primitivas de sincronização reutilizáveis.

## 2. Conceitos utilizados

- **Concorrência:** organização de tarefas que podem avançar de forma intercalada, aguardando umas pelas outras em determinados momentos.
- **Seção crítica:** trecho que acessa ou modifica um recurso compartilhado e precisa de proteção.
- **Mutex:** mecanismo de exclusão mútua; permite que apenas uma tarefa por vez execute uma operação protegida.
- **Semáforo:** mecanismo que controla permissões de acesso e permite que tarefas aguardem até que um recurso ou evento esteja disponível.
- **Deadlock:** situação em que tarefas ficam esperando indefinidamente por recursos retidos umas pelas outras.
- **Condição de corrida:** resultado incorreto ou imprevisível causado por acessos concorrentes sem coordenação adequada.

As classes `Mutex` e `Semaphore` foram implementadas em `src/core/synchronization.ts` e reutilizadas nos quatro cenários.

## 3. Implementação dos problemas

### 3.1 Jantar dos filósofos

Cinco filósofos alternam entre pensar e comer. Para comer, cada um precisa adquirir os dois garfos vizinhos. Cada garfo é representado por um semáforo binário, inicialmente com uma permissão.

O principal risco é o deadlock: todos podem pegar um garfo e ficar esperando pelo segundo. Para evitar essa situação, foi criado um semáforo de entrada com quatro permissões. Assim, no máximo quatro filósofos tentam adquirir garfos ao mesmo tempo, impedindo que os cinco formem uma espera circular completa. Ao terminar a refeição, os garfos e a permissão de entrada são liberados.

**O que observar na execução:** os filósofos pensam em momentos diferentes, conseguem comer sem usar o mesmo garfo simultaneamente e todos concluem as refeições.

### 3.2 Produtor e consumidor

O produtor gera dez itens e os coloca em um buffer com capacidade máxima de quatro posições. Dois consumidores retiram os itens.

Foram utilizados três mecanismos: o semáforo `empty` conta as posições livres; o semáforo `full` conta os itens disponíveis; e o mutex protege as operações de inserção e remoção da fila. Dessa forma, o produtor aguarda quando o buffer está cheio e os consumidores aguardam quando não há itens.

Ao final, o produtor coloca marcadores de encerramento para que os dois consumidores saibam que não existem mais itens a processar.

**O que observar na execução:** o buffer não ultrapassa a capacidade definida, não são removidos itens inexistentes e os dez itens produzidos são consumidos.

### 3.3 Leitores e escritores

Vários leitores podem consultar o mesmo dado simultaneamente, pois a leitura não o modifica. Já um escritor precisa de acesso exclusivo para alterar o valor compartilhado.

Um mutex protege a contagem de leitores ativos. O primeiro leitor bloqueia o recurso para escritores; os leitores seguintes podem compartilhar a leitura. Quando o último leitor termina, libera o recurso. Os escritores adquirem o recurso de forma exclusiva. Um semáforo de passagem (`turnstile`) organiza a entrada e evita que novos leitores ultrapassem continuamente um escritor que já está aguardando.

**O que observar na execução:** leituras podem ocorrer em conjunto, mas nenhuma leitura acontece durante uma escrita e o valor é alterado exclusivamente pelos escritores.

### 3.4 Barbeiro dorminhoco

A barbearia possui um barbeiro e três cadeiras de espera. Quando não há clientes, o barbeiro fica bloqueado aguardando uma sinalização. Quando um cliente chega, ele entra na fila se houver cadeira disponível; caso contrário, vai embora.

Um mutex protege a fila de espera. O semáforo `customers` avisa que existe cliente aguardando, enquanto `barberReady` e `completed` coordenam a chamada e o término do atendimento. O barbeiro atende os clientes aceitos até que a fila seja esvaziada.

**O que observar na execução:** clientes podem ocupar as cadeiras disponíveis, clientes excedentes são recusados e todos os clientes aceitos recebem atendimento.

## 4. Organização do código

O projeto foi dividido em módulos para facilitar a leitura e a manutenção:

- `src/core/synchronization.ts`: implementação reutilizável de mutex, semáforo, espera e intervalo aleatório.
- `src/problems/diningPhilosophers.ts`: simulação do jantar dos filósofos.
- `src/problems/producerConsumer.ts`: simulação do produtor e consumidor.
- `src/problems/readersWriters.ts`: simulação de leitores e escritores.
- `src/problems/sleepingBarber.ts`: simulação do barbeiro dorminhoco.
- `src/index.ts`: ponto de entrada, responsável por executar todos os cenários ou selecionar um cenário específico.

A configuração do TypeScript utiliza `strict: true`, reforçando a verificação estática e reduzindo erros relacionados a tipos antes da execução.

## 5. Como executar e testar

Com Node.js e npm instalados, executar na pasta do projeto:

```bash
npm install
npm start
```

Para executar um problema isoladamente:

```bash
npm run filosofos
npm run produtor-consumidor
npm run leitores-escritores
npm run barbeiro
```

Para verificar os tipos:

```bash
npm run check
```

A ordem das mensagens pode variar entre execuções porque as tarefas possuem tempos de espera aleatórios. O comportamento esperado, entretanto, deve respeitar as regras de sincronização descritas em cada problema.

## 6. Limitação técnica

Esta implementação utiliza concorrência assíncrona no event loop do Node.js, com semáforos e mutexes implementados em TypeScript. Isso permite demonstrar coordenação, espera e exclusão mútua entre tarefas assíncronas, mas não equivale a criar threads nativas executando simultaneamente em núcleos diferentes. A escolha mantém a implementação independente de bibliotecas externas de sincronização e permite observar os conceitos centrais da atividade.

## 7. Conclusão

A atividade demonstrou que a concorrência exige mecanismos de coordenação sempre que tarefas compartilham recursos. O mutex protege seções críticas, enquanto os semáforos controlam disponibilidade e ordem de acesso. Cada problema apresenta um desafio diferente: evitar deadlock, controlar um buffer limitado, permitir leituras simultâneas sem conflitar com escritas e coordenar uma fila de atendimento.

A divisão em módulos TypeScript tornou as soluções mais organizadas e permitiu reutilizar as primitivas de sincronização nos quatro cenários.

---

# Roteiro de apresentação — divisão das falas

A apresentação foi dividida em três partes, com uma sequência que começa pelos conceitos, passa pelas implementações e termina pela integração e conclusão. Cada integrante deve demonstrar o cenário pelo terminal quando chegar à sua parte.

## Integrante 1 — Luiz Rodrigues

**Parte:** introdução, conceitos e jantar dos filósofos.

**Fala sugerida:**

“Nosso trabalho implementa quatro problemas clássicos de concorrência usando TypeScript. Esses problemas mostram situações em que várias tarefas precisam acessar recursos compartilhados. Se esse acesso não for coordenado, podem acontecer condições de corrida, inconsistências e deadlocks.

Para organizar a solução, criamos duas primitivas principais: o mutex, que garante exclusão mútua, e o semáforo, que controla permissões de acesso. Elas estão em um módulo central e são reutilizadas nos outros problemas.

O primeiro cenário é o jantar dos filósofos. Temos cinco filósofos e cinco garfos. Cada filósofo precisa dos dois garfos vizinhos para comer. Se todos pegarem um garfo ao mesmo tempo, podem ficar esperando indefinidamente pelo segundo. Para evitar isso, limitamos a entrada de filósofos que tentam pegar garfos a quatro por vez. Assim, impedimos a espera circular entre os cinco. Depois de comer, cada filósofo libera os dois garfos.”

**Demonstração:** executar `npm run filosofos` e explicar os estados de pensamento, aquisição dos garfos e refeição.

## Integrante 2 — Jadson De Medeiros

**Parte:** produtor e consumidor; leitores e escritores.

**Fala sugerida:**

“O segundo problema é o produtor e consumidor. O produtor coloca itens em um buffer que possui limite de quatro posições, enquanto dois consumidores retiram esses itens. Usamos um semáforo para contar posições vazias, outro para contar itens disponíveis e um mutex para proteger a fila. Assim, o produtor não insere quando o buffer está cheio e os consumidores não retiram quando ele está vazio.

O terceiro problema é leitores e escritores. Vários leitores podem acessar o dado ao mesmo tempo, porque não fazem alterações. Um escritor, por outro lado, precisa de acesso exclusivo. A contagem de leitores é protegida por mutex. O primeiro leitor bloqueia a escrita e o último leitor libera o recurso. Também usamos um semáforo de passagem para organizar a entrada e evitar que escritores fiquem sendo ultrapassados continuamente por novos leitores.”

**Demonstração:** executar `npm run produtor-consumidor` e `npm run leitores-escritores`, destacando o limite do buffer e a exclusividade de escrita.

## Integrante 3 — Arkângelo Maycon

**Parte:** barbeiro dorminhoco, arquitetura TypeScript, testes e conclusão.

**Fala sugerida:**

“O quarto problema é o barbeiro dorminhoco. Temos um barbeiro, uma cadeira de atendimento e três cadeiras de espera. Quando não existem clientes, o barbeiro aguarda. Quando um cliente chega, ele ocupa uma cadeira se houver espaço; se a sala estiver cheia, vai embora.

A fila é protegida por mutex. Os semáforos sinalizam a chegada de clientes, a chamada para o atendimento e a conclusão do corte. Dessa forma, o barbeiro só atende quando existe alguém aguardando e a capacidade da sala é respeitada.

Na organização do projeto, separamos as primitivas de sincronização em um módulo central e cada problema em seu próprio arquivo. O TypeScript foi configurado em modo estrito, para ajudar a identificar problemas de tipos antes da execução. Também é possível executar cada cenário separadamente ou todos em sequência.

Concluímos que cada problema apresenta uma situação diferente de concorrência, mas todos reforçam a mesma necessidade: controlar o acesso aos recursos compartilhados. Com mutexes e semáforos, conseguimos organizar a execução e evitar os conflitos previstos em cada cenário.”

**Demonstração:** executar `npm run barbeiro` e, ao final, `npm start` para mostrar a execução integrada.

## Perguntas que a equipe deve saber responder

**1. Qual a diferença entre mutex e semáforo?**  
O mutex protege uma seção crítica para que apenas uma tarefa a execute por vez. O semáforo controla uma quantidade de permissões e pode coordenar o acesso a recursos ou sinalizar eventos.

**2. O que é deadlock?**  
É um bloqueio em que tarefas ficam esperando recursos que não são liberados, impedindo que continuem.

**3. Por que o buffer precisa de limite?**  
Para representar uma capacidade finita. O produtor deve esperar quando não há espaço e o consumidor deve esperar quando não há itens.

**4. Por que vários leitores podem acessar juntos, mas escritores não?**  
Porque leitores não modificam o dado. Uma escrita simultânea com outra leitura ou escrita poderia produzir resultados inconsistentes.

**5. O projeto cria threads nativas?**  
Não. Ele utiliza tarefas assíncronas do Node.js e primitivas de sincronização implementadas em TypeScript. O projeto demonstra a coordenação concorrente, mas não paralelismo real entre núcleos de CPU.
