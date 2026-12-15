# Exercícios práticos (Blackboard) — perguntas e respostas corretas

Extraído das tuas tentativas no Blackboard (só existem as dos exercícios que fizeste: 2, 4, 7, 8, 9).

## Exercício Prático 2

**1.** O AUC ( Area Under the Curve ) varia entre 0 e 1 e quanto mais próximo de 0, melhor o desempenho do classificador.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**2.** Relacione a métrica com o que avalia.

- Accuracy → **Percentagem de previsões corretas.**
- MAE → **Erro médio absoluto para regressão.**
- F1-Score → **Equilíbrio entre precisão e sensibilidade.**
- Matriz de Confusão → **Tabela com verdadeiros/falsos positivos/negativos.**
- Distratores: ROC-AUC; MSE; R quadrado; Silhouette Score
- Resultado: ✅

**3.** O agrupamento ( clustering ) é uma tarefa de aprendizagem supervisionada.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**4.** Relacione a técnica de validação com o seu objetivo.

- Hold-out → **Simples separação única entre treino e teste.**
- Cross-Validation → **Estimativa estável do erro médio em várias partições.**
- Leave-One-Out → **Usando apenas um exemplo para teste em cada iteração.**
- GridSearchCV → **Ajuste de hiperparâmetros com validação integrada.**
- Distratores: RandomizedSearchCV; Feature Scaling; One-Hot Encoding; Data Imputation
- Resultado: ✅

## Exercício Prático 4

**1.** A normalização escala todas as features para o intervalo [-1, 1].

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**2.** LASSO corresponde à regularização com penalização

- ✗ L2
- **✔** L1 ← escolheste
- Resultado: ✅

**3.** Associe as técnicas de pré-processamento à sua função típica.

- StandardScaler → **normaliza variáveis para ter média 0 e desvio padrão 1**
- One-Hot Encoding → **converte dados categóricos em variáveis binárias**
- PCA → **reduz a dimensionalidade**
- Binning → **agrupa valores contínuos em intervalos**
- Distratores: escala os valores para o intervalo [0, 1]; atribui números aos rótulos; transforma tudo em contínuo; transforma em hash
- Resultado: ✅

**4.** O objetivo da partição de dados é avaliar o desempenho em dados

- **✔** não vistos ← escolheste
- ✗ treinados
- Resultado: ✅

**5.** A função sigmoide transforma a saída de uma combinação linear de características num valor entre 0 e 1, que pode ser interpretado como a probabilidade de pertença à classe 1. Isto facilita a definição de uma fronteira de classificação e a estimativa de probabilidades.

- Resposta correta: **Verdadeiro**
- A tua resposta: Verdadeiro ✅

**6.** A Regressão Logística pode ser utilizada para prever valores contínuos como o preço de casas.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

## Exercício Prático 7

**1.** O objetivo do ensemble learning é combinar várias previsões para

- ✗ reduzir os erros e piorar a generalização.
- **✔** reduzir os erros e melhorar a generalização. ← escolheste
- ✗ aumentar os erros e melhorar a generalização.
- ✗ aumentar os erros e piorar a generalização.
- Resultado: ✅

**2.** Entre os métodos de boosting , qual é o papel do learning_rate ?

- ✗ Definir o número máximo de árvores.
- ✗ Determinar a taxa de amostragem das features .
- **✔** Controlar o passo de atualização de cada modelo ao longo da cadeia de boosting . ← escolheste
- ✗ Convergência do otimizador para o mínimo global.
- ✗ Selecionar a função de perda.
- Resultado: ✅

**3.** Na técnica de bagging , criam-se conjuntos de dados bootstrapped e treinam-se modelos independentes; a agregação das saídas dá o resultado

- ✗ inicial.
- **✔** final. ← escolheste
- ✗ nulo.
- ✗ parcial.
- Resultado: ✅

**4.** Na técnica de stacking , o meta-modelo aprende a melhor forma de combinar as previsões dos modelos de base com base no seu desempenho no conjunto de dados de teste.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**5.** Qual é a função principal de um VotingClassifie r em ensemble learning ?

- **✔** Combinar previsões de vários modelos para decidir a classe final por votação. ← escolheste
- ✗ Gerar novas amostras sintéticas para treino.
- ✗ Entrenar apenas modelos fracos.
- ✗ Selecionar o melhor modelo e ignorar os restantes.
- ✗ Aumentar a complexidade do único modelo.
- Resultado: ✅

**6.** O objetivo de [ selecione a opção correta ] é fornecer uma interpretação global e local de modelos de forma consistente.

- **✔** SHAP ← escolheste
- ✗ LASSO
- ✗ normalização
- ✗ aumento de dados
- Resultado: ✅

**7.** PDP mostra o efeito médio de uma feature sobre

- ✗ o valor.
- ✗ a probabilidade.
- **✔** a previsão. ← escolheste
- ✗ o resultado.
- ✗ a classificação.
- Resultado: ✅

## Exercício Prático 8

**1.** Um modelo de regressão linear produz um valor contínuo e ilimitado para cada [ selecione a opção correta ], ao contrário da Softmax que se destina a classificação.

- ✗ feature
- ✗ classe
- **✔** amostra ← escolheste
- ✗ valor contínuo
- Resultado: ✅

**2.** A função de ativação mais comum numa camada oculta que fornece não linearidade é [ selecione a opção correta ].

- ✗ Gaussian
- ✗ Tanh
- ✗ Sigmoid
- **✔** ReLU ← escolheste
- Resultado: ✅

**3.** A b ackpropagation ajusta os pesos a partir do erro calculado na saída da rede.

- Resposta correta: **Verdadeiro**
- A tua resposta: Verdadeiro ✅

**4.** As redes neuronais artificiais simulam o funcionamento de neurónios biológicos, permitindo aprender padrões a partir de dados através de pesos ajustáveis.

- Resposta correta: **Verdadeiro**
- A tua resposta: Verdadeiro ✅

**5.** A normalização de dados ajusta a escala de [ selecione a opção correta ] de entrada com o objetivo de estabilizar o treino.

- ✗ epochs
- ✗ pesos
- ✗ bias
- **✔** features ← escolheste
- Resultado: ✅

## Exercício Prático 9

**1.** Qual afirmação descreve melhor a aprendizagem não supervisionada?

- **✔** Não utiliza rótulos de saída para descobrir estruturas nos dados. ← escolheste
- ✗ É equivalente a classificação com múltiplas classes.
- ✗ Depende de dados rotulados para medir o desempenho.
- ✗ Utiliza apenas rótulos para treinar modelos.
- Resultado: ✅

**2.** Em clustering o objetivo é separar as observações maximizando as suas semelhanças num único grupo homogéneo global.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**3.** O K-Means é significativamente mais robusto a outliers do que o K-Medoids devido ao cálculo baseado em médias aritméticas.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**4.** Qual é uma característica típica do DBSCAN?

- ✗ Produz sempre clusters de forma esférica.
- ✗ Exige o número de clusters , k , constante.
- ✗ Só funciona com dados gaussianos.
- **✔** Não requer o número de clusters previamente definido. ← escolheste
- Resultado: ✅

**5.** A métrica Mean Squared Error (MSE) é comumente usada para avaliar diretamente a exatidão de um algoritmo de clustering baseado em rótulos verdadeiros.

- Resposta correta: **Falso**
- A tua resposta: Falso ✅

**6.** Qual é uma vantagem dos autoencoders para redução de dimensionalidade em comparação com PCA?

- ✗ Não requerem treino com dados de entrada.
- ✗ Não necessitam de regularização nem de escolhas de hiperparâmetros.
- ✗ Utilizam apenas ferramentas lineares.
- **✔** Podem modelar relações não lineares entre características. ← escolheste
- Resultado: ✅
