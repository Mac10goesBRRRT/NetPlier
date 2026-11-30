FROM python:3.6

ENV DEBIAN_FRONTEND=noninteractive

# Debian legt die mafft-Varianten (mafft-ginsi, mafft-linsi, mafft-einsi)
# nach /usr/lib/mafft/bin, nicht in den PATH
ENV PATH=/usr/lib/mafft/bin:$PATH

WORKDIR /work

# Pakete installieren
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential \
      mafft \
      schedtool \
      libpcap-dev \
 && rm -rf /var/lib/apt/lists/*

# Abhängigkeiten vor dem Code kopieren, damit der pip-Schritt im Cache bleibt
COPY requirements.txt netzob.patch /work/
RUN pip install --no-cache-dir numpy==1.19.5 \
 && pip install --no-cache-dir impacket \
 && pip install --no-cache-dir -r requirements.txt

# Netzob patchen (nur die installierte Datei in site-packages)
RUN patch -p1 "$(find /usr/local/lib -path '*/netzob/Import/PCAPImporter/PCAPImporter.py' | head -n 1)" -i netzob.patch

# Code kopieren und für Nicht-Root-User lesbar machen
COPY . /work
RUN chmod -R a+rX /work

CMD ["python3"]