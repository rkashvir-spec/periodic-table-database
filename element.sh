#!/bin/bash

# Define the PSQL command variable with clean formatting flags
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Step 2a: Check if an argument was provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# Step 2b: Determine if input is an atomic number or a text string
if [[ $1 =~ ^[0-9]+$ ]]
then
  # Query using the atomic_number column
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number = $1;")
else
  # Query using symbol or name columns
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1';")
fi

# Step 2c: Handle missing or non-existent database entries
if [[ -z $ELEMENT_DATA ]]
then
  echo "I could not find that element in the database."
else
  # Step 2d: Format and print output variables from the delimited database result
  echo "$ELEMENT_DATA" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
  do
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
  done
fi

