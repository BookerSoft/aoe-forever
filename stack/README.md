# Local dev stack

Runs MySQL, the schema migrations, RabbitMQ and (optionally) the lobby server.

```sh
cd stack
docker compose up -d --build db rabbitmq db-migrations   # schema v126
docker compose --profile seed run --rm db-seed            # AoE/RoR game types + test logins (wipes test tables)
docker compose --profile docker-server up -d --build server   # or run server natively, see below
```

Run the server natively instead (Python 3.12+):

```sh
cd server && pip install -r <(pipenv requirements)   # or pipenv install
sed 's/"db"/"127.0.0.1"/; s/"rabbitmq"/"127.0.0.1"/' ../stack/server-config.yml > /tmp/local-config.yml
CONFIGURATION_FILE=/tmp/local-config.yml python server.py
```

Ports: 8001 (QDataStream protocol, used by the Java client), 8002 (JSON lines), 4000 (control, localhost).

Test logins: `Host` and `Guest`, password `ananab`.
`python stack/smoke_test.py` logs in as Host and hosts an RoR game; expect a `game_launch` with `mod: ror`.
