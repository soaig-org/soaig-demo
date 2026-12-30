# Runs the tests beside the demonstration, for demo.sh.
FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa
WORKDIR /src
COPY go.mod ./
COPY tests ./tests
CMD ["go", "test", "-count=1", "./tests"]
