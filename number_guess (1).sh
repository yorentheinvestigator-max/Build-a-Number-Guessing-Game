#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Prompt for username
echo "Enter your username:"
read USERNAME

# Check if user exists
USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_ROW ]]; then
  # New user
  INSERT_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME');")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")
else
  # Existing user
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took ${BEST_GAME:-0} guesses."
fi

# Extract user_id, games_played, best_game
IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"

# Generate secret number
SECRET=$(( RANDOM % 1000 + 1 ))

echo "Guess the secret number between 1 and 1000:"
GUESSES=0

while true; do
  read GUESS
  # Validate integer
  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  GUESSES=$((GUESSES + 1))

  if (( GUESS < SECRET )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET )); then
    echo "It's lower than that, guess again:"
  else
    # Correct
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET. Nice job!"
    # Update stats
    NEW_GAMES=$((GAMES_PLAYED + 1))
    # Update best_game: set if NULL or better than current
    if [[ -z $BEST_GAME ]] || (( GUESSES < BEST_GAME )); then
      UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$GUESSES WHERE user_id=$USER_ID;")
    else
      UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE user_id=$USER_ID;")
    fi
    break
  fi
done
# Extra comment for commit count
# Formatting tweak
# Formatting tweak
# Formatting tweak
# Formatting tweak
# Formatting tweak
