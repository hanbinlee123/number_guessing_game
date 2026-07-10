#!/bin/bash
RANDOM_NUMBER=$(( ($RANDOM % 1000) + 1 ))
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo Enter your username:
read USERNAME

USER_ID=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
if [[ $USER_ID ]]
then
  GAMES_PLAYED=$($PSQL "SELECT COUNT(user_id) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT guess_amount FROM games WHERE user_id=$USER_ID ORDER BY guess_amount LIMIT 1")
  echo Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.
else
  echo "Welcome," $USERNAME"! It looks like this is your first time here."
  USERNAME_RESULT=$($PSQL "INSERT INTO users(name) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
fi

echo Guess the secret number between 1 and 1000:
read USER_GUESS
USER_ATTEMPTS=1

while [[ $USER_GUESS != $RANDOM_NUMBER ]]
do
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $USER_GUESS < $RANDOM_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  else
    echo "It's lower than that, guess again:"
  fi

  read USER_GUESS
  USER_ATTEMPTS=$(( $USER_ATTEMPTS + 1 ))
done

echo You guessed it in $USER_ATTEMPTS tries. The secret number was $RANDOM_NUMBER. Nice job!
GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guess_amount) VALUES($USER_ID, $USER_ATTEMPTS)")
