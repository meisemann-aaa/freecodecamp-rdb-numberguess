#!/bin/bash
# Random number guessing game

# Database connector
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
# Generate a random number 1 <= n <= 1000
RAND=$((RANDOM % 1000))

# Authenticate user to DB or create new user
AUTH() {
  USER=$1

  # Find if username exists
  USER_QUERY=$($PSQL "SELECT user_id FROM users WHERE username='$USER'")
  
  if [[ -z $USER_QUERY ]]
  then
    # If not exists, welcome as user
    echo "Welcome, $USER! It looks like this is your first time here."
  else
    # If exists, get additional userdata and display it 
    USERDATA=$($PSQL "SELECT games_played, best_game FROM users WHERE user_id=$USER_QUERY")
    IFS="|" read GAMES GUESSES <<< $USERDATA
    echo "Welcome back, $USER! You have played $GAMES games, and your best game took $GUESSES guesses."
  fi
}

# Insert game data at conclusion of game
INSERT_DATA() {
  USER=$1
  NUM_GUESSES=$2

  USER_QUERY=$($PSQL "SELECT user_id FROM users WHERE username = '$USER'")
  if [[ -z $USER_QUERY ]]
  then
    # if user does not exist, create a new record
    INSERT=$($PSQL "INSERT INTO users (username, games_played, best_game) VALUES ('$USER', 1, $NUM_GUESSES)")
  else
    # if user exists, pull relevant data from DB and update their record
    CUR_BEST=$($PSQL "SELECT best_game FROM users WHERE user_id=$USER_QUERY")
    BEST=$(($NUM_GUESSES < $CUR_BEST ? $NUM_GUESSES : $CUR_BEST))
    UPDATE=$($PSQL "UPDATE users SET games_played=games_played+1, best_game=$BEST WHERE username='$USER'")
  fi
}

# Main game loop
GAME_LOOP() {
  # get args and initialize game vars
  USERNAME=$1
  GUESS=0
  NUM_GUESSES=0

  # START GAME
  echo "Guess the secret number between 1 and 1000:"
  while [[ $GUESS != $RAND ]] 
  do
  read GUESS
    ((NUM_GUESSES++)) # increment number of guesses variable

    # game logic
    if [[ $GUESS =~ ^-?[0-9]+$ ]]
    then
      if [[ $GUESS > $RAND ]] # if greater
      then
        echo "It's lower than that, guess again:"
      elif [[ $GUESS < $RAND ]] # if less
      then
        echo "It's higher than that, guess again:"
      else # if correct, insert data, print, and exit
        INSERT_DATA $USERNAME $NUM_GUESSES
        echo "You guessed it in $NUM_GUESSES tries. The secret number was $RAND. Nice job!"
      fi
    else # input not valid
      echo "That is not an integer, guess again:"
    fi

  done

}

# Start
echo "Enter your username:"
read USERNAME
AUTH $USERNAME
GAME_LOOP $USERNAME
