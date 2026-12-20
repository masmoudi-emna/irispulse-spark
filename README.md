# IrisPulse — Big Data Analytics

Projet académique d'analyse de données cliniques et d'étude de la rétinopathie avec Apache Spark. Le pipeline suit quatre sprints : ingestion et SparkSQL, GraphFrames, Spark MLlib, puis Structured Streaming et Kafka.

> Prototype de recherche et de démonstration, non validé pour un usage clinique. Les scores rapportés sont proches du hasard ; ils ne permettent pas de prendre des décisions médicales.

## Architecture

```mermaid
flowchart LR
    A[CSV Mendeley] --> B[Bronze]
    B --> C[SparkSQL Silver]
    C --> D[Gold et GraphFrames]
    C --> E[Spark MLlib]
    E --> F[PipelineModel]
    C --> G[Simulation producteur Kafka]
    G --> H[irispulse-patients]
    H --> I[Spark Structured Streaming]
    F --> I
    I --> J[irispulse-predictions]
    I -. stockage si activé .-> K[MySQL]
    H --> L[Kafka UI]
    J --> L
```

## Organisation

```text
irispulse-spark/
├── Dockerfile
├── docker-compose.yml
├── .gitignore
├── README.md
├── spark_notebooks/
│   ├── 01_sparksql_medallion_simple.ipynb
│   ├── 02_graphframes_patients_simple.ipynb
│   ├── 03_sparkml_retinopathie_simple.ipynb
│   ├── 04_spark_streaming_kafka_simple.ipynb
│   └── 05_demo_soutenance_irispulse.ipynb
├── docs/          # rapport PDF et présentation PowerPoint
├── data/          # CSV, non versionné
├── lakehouse/     # Parquet, non versionné
├── models/        # modèles entraînés, non versionnés
├── checkpoints/   # état des requêtes streaming, non versionné
└── jars/          # JAR de secours éventuels, non versionnés
```

Les noms des notebooks ci-dessus sont les noms cibles. Renommer les éventuels suffixes de téléchargement « (1) » si nécessaire. Les données et résultats générés ne sont pas distribués avec le code.

## Reproduire sous Windows

Prérequis : Git, Docker Desktop démarré en mode Linux, Docker Compose et accès Internet pour le build initial.

```powershell
git clone https://github.com/masmoudi-emna/irispulse-spark.git
Set-Location irispulse-spark
New-Item -ItemType Directory -Force data,lakehouse,models,checkpoints,jars,spark_notebooks,docs
```

Si le dépôt existe déjà sur votre ordinateur, ne pas le recloner : effectuer seulement `Set-Location 'C:\les projets\projet big data'`.

Télécharger le fichier CSV sur [Mendeley Data](https://data.mendeley.com/datasets/dsjcb6pyd8/1), version 1, dans `data/`. Le nom et le chemin attendus doivent correspondre à la cellule de configuration du notebook 01. Ne pas publier le CSV ni des données individuelles.

Pour une configuration locale plus sûre, externaliser les mots de passe MySQL dans un fichier `.env` ignoré par Git, puis adapter les variables de Compose et les paramètres JDBC des notebooks. Le fichier `.env` est chargé par Compose pour l'interpolation ; il ne doit pas être publié. Exemple de noms de variables : `MYSQL_ROOT_PASSWORD`, `MYSQL_PASSWORD`. Adapter également le healthcheck MySQL si nécessaire.

```powershell
docker compose up -d --build
docker compose ps
```

| Service | Depuis Windows | Depuis le réseau Docker |
| --- | --- | --- |
| JupyterLab | http://localhost:8888 | spark:8888 |
| Spark UI, application active | http://localhost:4040 | spark:4040 |
| Kafka UI | http://localhost:8081 | kafka-ui:8080 |
| Kafka | localhost:9095 | kafka:9092 |
| MySQL | localhost:3307 | mysql:3306 |

Les endpoints sont ceux du fichier Compose fourni pour IrisPulse. Le notebook Jupyter ouvert sans jeton est réservé à une démonstration locale ; ne pas exposer ce service sur Internet.

## Ordre d'exécution

1. Notebook 01 : charger, contrôler, nettoyer, écrire le Silver/Gold, exécuter les requêtes SQL et visualiser les agrégats.
2. Notebook 02 : construire les sommets et arêtes, calculer les métriques GraphFrames, enregistrer les résultats.
3. Notebook 03 : préparer les variables, séparer les ensembles, comparer les modèles et sauvegarder le PipelineModel clinique.
4. Notebook 04 : lancer le producteur et les traitements Structured Streaming, inspecter les topics, vérifier les checkpoints et arrêter proprement les requêtes.
5. Notebook 05 : démonstration interactive. Préparer le modèle et la requête, simuler un événement issu du SQL Spark, vérifier l'identifiant dans `irispulse-demo-patients` puis `irispulse-demo-predictions` (topics dédiés au notebook 05), comparer les résultats dans le notebook. Activer MySQL seulement si la configuration et le test JDBC le permettent. Arrêter les requêtes actives à la fin.

Pour une soutenance, exécuter au préalable les notebooks 01–03. Ouvrir Jupyter et Kafka UI côte à côte. Ne pas lancer deux consommateurs ou démonstrations concurrents sans maîtriser leurs sorties et checkpoints. Pour montrer un nouvel événement, utiliser un identifiant de démonstration unique et le rechercher dans les deux topics.

## Résultats observés dans les notebooks

- 3 068 lignes lues, dont 2 000 doublons exacts ; 1 068 observations retenues (531 RET=0, 537 RET=1).
- Graphe : 1 068 sommets, 12 612 arêtes orientées et réciproques, 12 composantes connexes.
- Spark MLlib : AUC ROC test de 0,5071 pour le modèle clinique et 0,5369 pour l'enrichissement par le graphe. Gain de 0,0298, mais les performances restent insuffisantes pour un usage clinique.
- Une prédiction de démonstration est observable dans le notebook 05 (classe 0, score classe 1 ≈ 0,3445). Le notebook 04 n'a pas fourni de sorties complètes à auditer ; la validation de fin du notebook 05 est également incomplète. La persistance MySQL n'est pas démontrée.

## Versionner proprement sur GitHub

Le dépôt initial existe déjà sur la branche `main`. Ne pas refaire `git init` ni recréer `origin`.

Vérifier que le fichier `.gitignore` contient au minimum :

```gitignore
data/
lakehouse/
models/
checkpoints/
jars/*.jar
.env
.env.*
!.env.example
**/.ipynb_checkpoints/
__pycache__/
```

Déposer les documents PDF et PPTX dans `docs/`. Avant publication, revoir les contenus et sorties des notebooks, masquer les identifiants et supprimer les données individuelles, mots de passe ou secrets. Les mots de passe réels ne doivent figurer dans aucun fichier versionné. Si un secret a déjà été commité, le révoquer ou le changer et traiter l'historique du dépôt ; le seul ajout dans .gitignore ne suffit pas.

```powershell
Set-Location 'C:\les projets\projet big data'
git status
git remote -v
git branch --show-current
git add Dockerfile docker-compose.yml .gitignore README.md spark_notebooks/ docs/
git diff --cached --stat
git diff --cached
git commit -m "feat: pipeline IrisPulse, documentation et démonstration"
git push origin main
```

Vérifier le dépôt GitHub après le push. Si le push est rejeté parce que le distant a évolué, examiner les changements avant de synchroniser ; ne pas utiliser `git push --force`.

Pour arrêter l'environnement sans effacer les volumes :

```powershell
docker compose down
```

## Références

- [Mendeley Data, version 1, DOI 10.17632/dsjcb6pyd8.1](https://data.mendeley.com/datasets/dsjcb6pyd8/1)
- [The Scrum Guide (2020)](https://scrumguides.org/scrum-guide.html)
- [Apache Spark — Structured Streaming + Kafka](https://spark.apache.org/docs/latest/streaming/structured-streaming-kafka-integration.html)
- [GitHub — Ajouter un projet local à GitHub](https://docs.github.com/en/repositories/creating-and-managing-repositories/adding-locally-hosted-code-to-github)
- [GitHub — Suppression des données sensibles d'un dépôt](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)

**Auteur :** Emna Masmoudi — Projet IrisPulse.
