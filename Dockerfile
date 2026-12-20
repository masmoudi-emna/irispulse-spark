FROM jupyter/all-spark-notebook:x86_64-ubuntu-22.04

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/local/spark/jars

# Connecteur JDBC MySQL
RUN curl -fSL -O https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.3.0/mysql-connector-j-8.3.0.jar

# Connecteurs Structured Streaming <-> Kafka (adapter si la version Spark/Scala diffère)
RUN curl -fSL -O https://repo1.maven.org/maven2/org/apache/spark/spark-sql-kafka-0-10_2.12/3.5.1/spark-sql-kafka-0-10_2.12-3.5.1.jar \
    && curl -fSL -O https://repo1.maven.org/maven2/org/apache/spark/spark-token-provider-kafka-0-10_2.12/3.5.1/spark-token-provider-kafka-0-10_2.12-3.5.1.jar \
    && curl -fSL -O https://repo1.maven.org/maven2/org/apache/kafka/kafka-clients/3.5.1/kafka-clients-3.5.1.jar \
    && curl -fSL -O https://repo1.maven.org/maven2/org/apache/commons/commons-pool2/2.11.1/commons-pool2-2.11.1.jar

# GraphFrames (API Python s'appuyant sur GraphX)
RUN curl -fSL -O https://repos.spark-packages.org/graphframes/graphframes/0.8.3-spark3.5-s_2.12/graphframes-0.8.3-spark3.5-s_2.12.jar

RUN pip install --no-cache-dir \
    graphframes==0.6 \
    kafka-python \
    pymysql \
    scikit-learn \
    matplotlib \
    seaborn

USER ${NB_UID}
WORKDIR /home/jovyan/ateliers