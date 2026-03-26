#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  echo -e "\nWelcome to Sam's Salon, how can we help you?"

  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    # display services offered
    echo "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  # if input is not valid
  if [[ -z $SERVICE_NAME ]]
  then
    # send to main menu
    MAIN_MENU "We don't have that service. Kindly pick from what we have above"
  else
    # Prompt phone
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    #check if customer exists
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

    # if customer does not exist
    if [[ -z $CUSTOMER_NAME ]]
    then
      # get customer's name
      echo -e "\nWhat is your name?"
      read CUSTOMER_NAME

      # insert new customer
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
    fi

    # get customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

    # Prompt booking appointment
    echo -e "\nWhat time would you like to book your $(echo $SERVICE_NAME | sed 's/^ *//g')?"
    read SERVICE_TIME

    # insert appointment
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(time,customer_id,service_id) VALUES('$SERVICE_TIME',$CUSTOMER_ID,$SERVICE_ID_SELECTED)")
    
    echo -e "\nI have you put down for a $(echo $SERVICE_NAME | sed 's/^ *//g') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed 's/^ *//g')."
  fi
}

MAIN_MENU
