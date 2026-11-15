# Previsão do Tempo — CPTEC/INPE

Aplicativo desenvolvido em **Flutter** para a disciplina de **Programação para Dispositivos Móveis II** (Prof. Arley). O objetivo do projeto é permitir a consulta prática da previsão do tempo em cidades brasileiras utilizando os dados oficiais em XML disponibilizados pelo **CPTEC/INPE**.

---

## Funcionalidades Implementadas

- **Pesquisa de Cidades Brasileiras:** Busca de municípios diretamente na API do CPTEC/INPE, com tratamento automático de acentuação e espaços. Também conta com sugestões de capitais e acesso rápido às buscas recentes.
- **Seleção de Localidade:** Exibição clara dos resultados encontrados com o nome da cidade, a sigla do estado (UF) e o código identificador oficial do CPTEC utilizado nas consultas seguintes.
- **Previsão para 4 Dias:** Apresentação completa dos dias retornados pelo serviço, destacando para cada data:
  - Temperaturas mínima e máxima em graus Celsius (°C).
  - Condição climática traduzida das siglas técnicas do CPTEC para descrições legíveis e ícones ilustrativos.
  - Índice Ultravioleta (IUV) com classificação de intensidade (quando disponível).
  - Data oficial de atualização informada pelo serviço.
- **Visualização em Gráficos:**
  - **Gráfico de Linhas:** Comparação visual entre as temperaturas mínimas e máximas ao longo dos quatro dias, acompanhado de resumo da maior máxima, menor mínima e amplitude térmica.
  - **Gráfico de Barras:** Evolução diária do Índice UV colorido de acordo com a escala de radiação solar.
- **Atualização e Tratamento de Erros:**
  - Botão de atualização rápida e gesto de *pull-to-refresh* na tela de previsão.
  - Telas dedicadas de feedback para carregamento, cidade não encontrada, falha de conexão e previsão indisponível.
  - Leitura segura do XML, evitando falhas caso algum campo opcional (como o IUV) não seja enviado pelo servidor.
- **Identificação da Fonte:** Atribuição visível ao **CPTEC/INPE** nas telas do aplicativo e na seção "Sobre".

---

## Como Executar o Projeto

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado (versão 3.x ou superior).
- Um emulador Android/iOS ativo ou dispositivo físico conectado.

### Passo a passo

1. Clone este repositório e acesse a pasta do projeto:
   ```bash
   git clone <https://github.com/Stefan0212/5-Semestre.git>
   cd atividade_2_previsao_do_tempo
   ```

2. Instale as dependências:
   ```bash
   flutter pub get
   ```

3. Execute o aplicativo:

   - **No Android (Emulador ou aparelho físico via USB):**
     ```bash
     flutter run -d android
     ```
   - **No Chrome (Web):**
     Como o servidor do CPTEC/INPE não inclui cabeçalhos de CORS (`Access-Control-Allow-Origin`), o Chrome bloqueia chamadas diretas por segurança do navegador. Para testar na Web, execute com a flag de desenvolvimento:
     ```bash
     flutter run -d chrome --web-browser-flag "--disable-web-security"
     ```

4. *(Opcional)* Para rodar os testes automatizados de parser XML e interface:
   ```bash
   flutter test
   ```

---

## Bibliotecas Utilizadas

| Biblioteca | Finalidade no projeto |
| :--- | :--- |
| **`http`** | Realiza as requisições HTTP para os endpoints de busca de localidades e previsão de 4 dias do CPTEC/INPE. |
| **`xml`** | Faz a leitura e extração dos nós dos arquivos XML retornados pelo serviço. |
| **`fl_chart`** | Renderiza os gráficos interativos de linhas (temperaturas mínima e máxima) e de barras (Índice UV). |
| **`shared_preferences`** | Armazena dados localmente no dispositivo de forma simples e persistente. |
| **`intl`** | Auxilia na formatação padronizada de datas e informações textuais. |

---

## Estratégia de Persistência Local

Para que o usuário não precise pesquisar a mesma cidade toda vez que abrir o aplicativo — e também possa consultar os últimos dados mesmo quando estiver sem internet — utilizamos o pacote `shared_preferences` (`lib/services/storage_service.dart`) para salvar três informações no dispositivo em formato JSON:

1. **Última Cidade Selecionada:** Guarda o código (`id`), nome e UF do último município escolhido.
2. **Cache da Previsão do Tempo:** Salva a última previsão de 4 dias consultada (tanto a geral quanto por código de cidade). Caso ocorra uma falha de conexão ao abrir ou atualizar o app, o usuário pode visualizar os dados salvos anteriormente no aparelho.
3. **Histórico de Cidades Recentes:** Mantém uma lista das últimas localidades consultadas (até 8 cidades) na tela inicial de pesquisa para facilitar novas consultas com apenas um toque, permitindo também remover itens individualmente.

---

## Estrutura Principal do Código

```text
lib/
├── controllers/
│   └── weather_controller.dart    # Gerenciamento de estado, buscas e integração com o cache
├── models/
│   ├── cidade.dart                # Modelo de localidade (id, nome, uf)
│   ├── previsao_cidade.dart       # Dados gerais da previsão e data de atualização
│   └── previsao_dia.dart          # Dados diários (data, mín, máx, sigla, IUV)
├── screens/
│   ├── splash_screen.dart         # Tela de abertura
│   ├── search_screen.dart         # Pesquisa de cidades, histórico e sugestões
│   ├── search_results_screen.dart # Seleção da localidade encontrada
│   ├── forecast_screen.dart       # Previsão detalhada para os 4 dias
│   ├── charts_screen.dart         # Gráficos de temperatura e Índice UV
│   └── about_screen.dart          # Informações do app e créditos ao CPTEC/INPE
├── services/
│   ├── cptec_service.dart         # Requisições HTTP, decodificação ISO-8859-1 e parser XML
│   └── storage_service.dart       # Persistência local com SharedPreferences
├── utils/
│   ├── app_theme.dart             # Paleta de cores e tema visual
│   └── condicoes_tempo.dart       # Tradução das 39 siglas do CPTEC/INPE e classificação UV
├── widgets/
│   ├── weather_illustration.dart  # Ilustrações das condições climáticas
│   └── weather_state_views.dart   # Componentes de carregamento, vazio e erro
└── main.dart                      # Ponto de entrada e barra de navegação
```

---

## Capturas de Tela

| Pesquisa de Cidades | Resultados da Busca | Previsão de 4 Dias |
| :---: | :---: | :---: |
| ![Pesquisa](screenshots/01_pesquisa.png) | ![Resultados](screenshots/02_resultados.png) | ![Previsão](screenshots/03_previsao.png) |

| Gráfico de Temperatura | Gráfico de Índice UV | Hitórico |
| :---: | :---: | :---: |
| ![Gráfico Temperatura](screenshots/04_grafico_temperatura.png) | ![Gráfico UV](screenshots/05_grafico_uv.png) | ![Histórico](screenshots/06_historico.png) |

---

## Fonte dos Dados

Os dados meteorológicos exibidos neste aplicativo são disponibilizados pelo **CPTEC/INPE** (Centro de Previsão de Tempo e Estudos Climáticos / Instituto Nacional de Pesquisas Espaciais).
