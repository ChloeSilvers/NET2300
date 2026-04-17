#!/bin/bash

DB_USER="logapp"
DB_PASS="logapp123"
DB_NAME="logdb"
DB_PORT="3307"
DB_FILE="dbmigrate.log"

PENDING=$(mysql -h 127.0.0.1 -u$DB_USER -p$DB_PASS -P $DB_PORT $DB_NAME -N -B -e "SELECT id, message FROM logs WHERE status='pending';")

echo "$PENDING" | while IFS=$'\t' read -r ID CMD; do
if [ ! -z "$ID" ] ; then
echo "$(date): Executing ID $ID -> $CMD" | tee -a $LOG_FILE

OUTPUT=$(eval "$CMD" 2>&1)
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ] ; then
mysql -h 127.0.0.1 -u$DB_USER -p$DB_PASS -P $DB_PORT $DB_NAME -e "UPDATE logs SET status='done' WHERE id=$ID;"
mysql -h 127.0.0.1 -u$DB_USER -p$DB_PASS -P $DB_PORT $DB_NAME -e "INSERT INTO execution_log (log_id, output, exit_code) VALUES ($ID, '$OUTPUT', 0);"
echo "Result: Success!! yay!" >> $LOG_FILE
else
mysql -h 127.0.0.1 -u$DB_USER -p$DB_PASS -P $DB_PORT $DB_NAME -e "UPDATE logs SET status='error' WHERE id=$ID;"
mysql -h 127.0.0.1 -u$DB_USER -p$DB_PASS -P $DB_PORT $DB_NAME -e "INSERT INTO execution_log (log_id, output, exit_code) VALUES ($ID, '$OUTPUT', 0);"
echo "Result: Error :( (Exit Code $EXIT_CODE)" >> $LOG_FILE
fi
fi
done
