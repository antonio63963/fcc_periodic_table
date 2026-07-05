#! /bin/bash

PSQL="psql --username=postgres --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
  then
    echo "Please provide an element as an argument."
    exit
  else 
    ELEMENT_DATA=""
    if [[ $1 =~ ^[0-9]+$ ]]
      then
        ELEMENT_DATA=$($PSQL "SELECT * FROM elements 
        LEFT JOIN properties ON properties.atomic_number=elements.atomic_number
        WHERE elements.atomic_number=$1")
        
      elif [[ $1 =~ ^[A-Z]+$ ]] 
        then
          ELEMENT_DATA=$($PSQL "SELECT * FROM elements
          LEFT JOIN properties ON properties.atomic_number=elements.atomic_number
          WHERE name LIKE '$1%'")

    fi 
    if [[ -z $ELEMENT_DATA ]]
      then
        echo -e "Element not found..."
      else 
      echo "$ELEMENT_DATA"
        echo "$ELEMENT_DATA" | while IFS='|' read -r  ATOMIC_NUMBER SYMBOL NAME T_ID TYPE MASS MELTING_POINT BOILING_POINT
        do
          echo "The element with atomic number $1 is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POIN celsius and a boiling point of $BOILING_POINT celsius."  
        done  
    fi 
            

fi

