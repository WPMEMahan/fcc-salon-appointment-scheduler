#!/bin/bash

show_services() {
    psql --username=freecodecamp --dbname=salon -t -c "SELECT service_id || ') ' || name FROM services ORDER BY service_id;" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | while read -r line; do
        echo "$line"
    done
}

show_services

while true; do
    show_services
    echo -n "Please enter the service ID: "
    read SERVICE_ID_SELECTED

    SERVICE_EXISTS=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT COUNT(*) FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

    if [ "$SERVICE_EXISTS" -eq 0 ]; then
        echo "I could not find that service. What would you like today?"
        continue
    else
        break
    fi
done


echo -n "What's your phone number? "
read CUSTOMER_PHONE

CUSTOMER_ID=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

if [ -z "$CUSTOMER_ID" ]; then
    echo -n "What's your name? "
    read CUSTOMER_NAME
    psql --username=freecodecamp --dbname=salon -c "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');"
    CUSTOMER_ID=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
else
    CUSTOMER_NAME=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE';" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
fi

echo -n "What time would you like your appointment? "
read SERVICE_TIME

psql --username=freecodecamp --dbname=salon -c "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');"

SERVICE_NAME=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

exit 0