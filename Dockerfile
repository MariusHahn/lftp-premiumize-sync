FROM alpine:latest
RUN apk add --no-cache lftp
RUN mkdir -p /mnt

ENV CRON_INTERVAL="*/5"

RUN <<'EOF' cat > /usr/local/bin/healthcheck.sh
#!/bin/sh
if [[ ! -e "$MOUNT_CHECK_PATH" ]]; then
  echo "Filesystem not properly mounted" >&2
  exit 1
fi
ls "$MOUNT_CHECK_PATH"
lftp -u "$USERNAME,$PASSWORD" sftp.premiumize.me -e "ls $REMOTE_BASE; bye"
EOF
RUN chmod +x /usr/local/bin/healthcheck.sh

ENV MOUNT_CHECK_PATH="/usr/local/bin/healthcheck.sh"

RUN <<'EOF' cat > /usr/local/bin/sync.sh
#!/bin/sh
if [[ ! -e "$MOUNT_CHECK_PATH" ]]; then
  echo "Filesystem not properly mounted" >&2
  exit 1
fi
echo "start premiumize sync"
flock -n /tmp/lftp.lock lftp \
  -e "mirror --use-pget-n=5 --delete --verbose $REMOTE_BASE /mnt" \
  -u "$USERNAME,$PASSWORD" \
  sftp.premiumize.me
echo "end premiumize sync"
EOF
RUN chmod +x /usr/local/bin/sync.sh

RUN <<'EOF' cat > /usr/local/bin/entrypoint.sh
#!/bin/sh
echo "${CRON_INTERVAL} * * * * /usr/local/bin/sync.sh" > /etc/crontabs/root
exec "$@"
EOF
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["crond", "-f", "-l", "2"]

