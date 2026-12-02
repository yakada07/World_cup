#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

insert_team() {
  TEAM_NAME="$1"
  INSERT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES ('$TEAM_NAME');")
  #echo "Füge Team hinzu: $TEAM_NAME"
}

get_team_id(){
TEAM_NAME="$1"
TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME';")
echo "$TEAM_ID"
}

insert_game(){
  YEAR="$1"
  ROUND="$2"
  WINNER="$3"
  OPPONENT="$4"
  WINNER_GOALS="$5"
  OPPONENT_GOALS="$6"
  INSERT_GAME=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES ($1,'$2',$3,$4,$5,$6);") 
  #echo "insert Game"
}




cat "games.csv" | while IFS=',' read -r year round winner opponent winner_goals opponent_goals

do
  #echo "Year: $year Round: $round Winner: $winner Opponent: $opponent winner_goals: $winner_goals opponent_goals: $opponent_goals"
  
  #skip first row
  if [[ $winner != 'winner' ]]
    then
    
    #ADD UNIQUE TEAMS
    #get winner_id
    WINNER_TEAM_ID=$(get_team_id "$winner")
    #winner team nicht vorhanden
    if [[ -z $WINNER_TEAM_ID ]]
      then
      #team add
      insert_team "$winner"

      WINNER_TEAM_ID=$(get_team_id "$winner")

    fi
    
    #get_opponent_id
    OPPONENT_TEAM_ID=$(get_team_id "$opponent")
    #opponent team nicht vorhanden
    if [[ -z $OPPONENT_TEAM_ID ]]
      then
      #team add
      insert_team "$opponent"
      OPPONENT_TEAM_ID=$(get_team_id "$opponent")
    fi

   
     #insertdata
    insert_game "$year" "$round" "$WINNER_TEAM_ID" "$OPPONENT_TEAM_ID" "$winner_goals" "$opponent_goals"
    #echo -e "\nWINNER:$WINNER_TEAM_ID, $winner; Opponent: $OPPONENT_TEAM_ID, $opponent;"
    #echo -e "Insert $year $round $WINNER_TEAM_ID $OPPONENT_TEAM_ID $winner_goals $opponent_goals"
   
 
  fi
done
