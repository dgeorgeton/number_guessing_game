#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"


## STARTING VARIABLES ##
SECRET=$(( (RANDOM % 1000) + 1 ))
COUNT=1


## FUNCTIONS ##
CHECKNAME() {
  read NAME
  CHECK=$($PSQL "SELECT name FROM users WHERE name = '$NAME'")
  if [[ -z $CHECK ]]
  then
    ADDNAME=$($PSQL "INSERT INTO users(name) VALUES('$NAME')")
    echo -e "Welcome, $NAME! It looks like this is your first time here."
    GAMENUM=0
    HIGHS=0
  else
    DATA=$($PSQL "SELECT * FROM users WHERE name = '$NAME'")
    IFS="|" read -r USERID NAME GAMENUM HIGHS <<< $DATA
    
      echo -e "Welcome back, $NAME! You have played $GAMENUM games, and your best game took $HIGHS guesses." 
    
  fi
}

GUESSING() {
  read GUESS
  while [[ $GUESS != $SECRET ]]
  do
    if [[ $GUESS =~ ^[0-9]+$ ]] # check if number
    then
      if (( $GUESS < $SECRET ))
      then
        echo -e "It's higher than that, guess again:"
      else
        echo -e "It's lower than that, guess again:"
      fi
      COUNT=$(( $COUNT + 1 )) # increment counter
      read GUESS
    else # if not a number
      echo That is not an integer, guess again:
      read GUESS
    fi
  done
  #echo You guessed it in $COUNT tries. The secret number was $SECRET. Nice Job!

}

UPDATEDATA() {
  GAMENUM=$(( $GAMENUM + 1 ))
  if [[ $HIGHS -eq 0 || $COUNT -lt $HIGHS ]] 
  then
    HIGHS=$COUNT
  fi
  UPDATE=$($PSQL "UPDATE users SET number_games = $GAMENUM, highschore = $HIGHS WHERE name = '$NAME'")
}


## MAIN BODY ##

echo Enter your username:
CHECKNAME 
echo -e "Guess the secret number between 1 and 1000:"
GUESSING
UPDATEDATA
echo -e "You guessed it in $COUNT tries. The secret number was $SECRET. Nice job!"
