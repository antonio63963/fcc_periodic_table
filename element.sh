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
        ELEMENT_DATA=$($PSQL "SELECT elements.atomic_number, symbol, name, types.type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements 
        LEFT JOIN properties ON properties.atomic_number=elements.atomic_number
        LEFT JOIN types USING(type_id)
        WHERE elements.atomic_number=$1")
        
      elif [[ $1 =~ ^[a-zA-Z]+$ ]] 
        then
          ELEMENT_DATA=$($PSQL "SELECT elements.atomic_number, symbol, name, types.type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements
          LEFT JOIN properties ON properties.atomic_number=elements.atomic_number
          LEFT JOIN types USING(type_id)
          WHERE name ILIKE '$1' OR symbol ILIKE '$1'")

    fi 
    if [[ -z $ELEMENT_DATA ]]
      then
        echo "I could not find that element in the database."
      else 
        echo "$ELEMENT_DATA" | while IFS='|' read -r  ATOMIC_NUMBER SYMBOL NAME TYPE MASS MELTING_POINT BOILING_POINT
        do
          TYPE=$(echo $TYPE | xargs)
          NAME=$(echo $NAME | xargs)
          SYMBOL=$(echo $SYMBOL | xargs)
          MASS=$(echo $MASS | xargs)
          MELTING_POINT=$(echo $MELTING_POINT | xargs)
          BOILING_POINT=$(echo $BOILING_POINT | xargs)
          echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."  
        done  
    fi 
            

fi

