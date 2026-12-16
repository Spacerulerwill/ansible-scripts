#!/bin/bash -e

HOSTNAME=$(hostname)
DATE=$(date +%F)

LOCAL_BACKUP="/root/${HOSTNAME}-${DATE}-backup.tar.zst"
REMOTE_BACKUP="remote:docker-backups"

echo "Starting backup ${DATE} for ${HOSTNAME}"

cd /opt || exit 1

echo "Taking down all Docker Compose services"
for compose_file in services/*/compose.yaml; do
  echo "Bringing down stack using $compose_file"
  docker compose -f "$compose_file" down
done

echo "Compressing bind mounts to local file"
tar -I 'zstd -3' -cf "$LOCAL_BACKUP" services

echo "Bringing up all Docker Compose services"
for compose_file in services/*/compose.yaml; do
  echo "Bringing up stack using $compose_file"
  docker compose -f "$compose_file" up -d
done

echo "Uploading backup to cloud"
rclone copy --progress "$LOCAL_BACKUP" "$REMOTE_BACKUP"

echo "Cleaning up local backup"
rm -f "$LOCAL_BACKUP"

echo "Backup completed successfully"