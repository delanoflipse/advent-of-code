FROM racket/racket:8.17-full
RUN apt-get update && apt-get install -y --no-install-recommends git \
 && rm -rf /var/lib/apt/lists/*
# Language server for the Magic Racket extension
RUN raco pkg install --auto --batch racket-langserver
