#!/bin/bash

shopt -s extglob

export Red="\033[31m"
export Green="\033[32m"
export Reset="\033[0m"


if [[ ! -d ~/.DBMS ]]; then
    mkdir ~/.DBMS
    chmod 700 ~/.DBMS
fi

echo "Welcome to DBMS"


export PS3="DBMS>>"
menu=("CreateDB" "ListAllDB" "ConnectDB" "RemoveDB" "Exit")

select choice in ${menu[@]}
do
    case $REPLY in
        1 | "CreateDB")
            echo "Your Choice is CreateDB ......."
            read -r -p "Enter Database Name: " dbName
            
            dbName=$(tr " " "_" <<< "$dbName")
            
            if [[ -z "$dbName" ]]; then
                echo -e "$Red Error 102: Name of DB Can't be empty $Reset"
                sleep 1
                continue
            fi

            if [[ "$dbName" == [0-9]* ]]; then
                echo -e "$Red Error 101: Name of DB Can't Start Numbers $Reset"
                sleep 1
            else
                case $dbName in
                    +([a-zA-Z0-9_]))
                        if [[ -d ~/.DBMS/$dbName ]]; then
                            echo -e "$Red Error 103: Database Already Exists $Reset"
                            sleep 1
                        else
                            mkdir ~/.DBMS/$dbName
                            if (($? == 0)); then
                                echo -e "$Green DB Created Successfully $Reset"
                                sleep 1
                            else
                                echo -e "$Red Error: System failed to create DB (Permission?) $Reset"
                            fi
                        fi
                        ;;
                    *)
                        echo -e "$Red Error 104: Name Contains Special Characters $Reset"
                        sleep 1
                        ;;
                esac
            fi
            ;;
            
        2 | "ListAllDB")
            echo "Your Choice is ListAllDB ......."
            
            if [[ ! -d ~/.DBMS ]]; then
                mkdir ~/.DBMS
                echo -e "$Red Warning: Root ~/.DBMS was missing. Recreated. $Reset"
                sleep 1
            fi
            
            dbs=$(ls -F ~/.DBMS | grep '/' | tr -d '/')
            if [[ -z "$dbs" ]]; then
                echo -e "$Red Error 107: DBMS Empty No DataBases for Listing $Reset"
                sleep 1
            else
                echo "$dbs"
                sleep 1
            fi
            ;;
            
        3 | "ConnectDB")
            echo "Your Choice is ConnectDB ......."
            read -r -p "Enter Database Name: " dbName
            
            if [[ -z "$dbName" ]]; then
                echo -e "$Red Error 102: Input cannot be empty $Reset"
                sleep 1
                continue
            fi

            if [[ -d ~/.DBMS/$dbName ]]; then
                PWD_BEFORE=$PWD
                cd ~/.DBMS/$dbName || { 
                    echo -e "$Red Error: Access Denied $Reset"
                    sleep 1
                    continue
                }
                
                export DB_NAME="$dbName"
                export PS3="$dbName>>"
                
                echo -e "$Green Connected to $dbName $Reset"
                sleep 1

                if [[ -f "$PWD_BEFORE/table.sh" ]]; then
                    source "$PWD_BEFORE/table.sh"
                else
                    echo -e "$Red Error: table.sh script not found! $Reset"
                    sleep 1
                fi
                
                cd "$PWD_BEFORE" 2>/dev/null || cd ~
                export PS3="DBMS>>"
            else
                echo -e "$Red Error 404: Database Not Found $Reset"
                sleep 1
            fi
            ;;
            
        4 | "RemoveDB")
            echo "Your Choice is RemoveDB ......."
            read -r -p "Enter Database Name to Drop: " dbName
            
            if [[ -d ~/.DBMS/$dbName ]]; then
                rm -r ~/.DBMS/$dbName
                if (($? == 0)); then
                    echo -e "$Green Database Dropped Successfully $Reset"
                    sleep 1
                else
                    echo -e "$Red Error: Failed to drop DB $Reset"
                    sleep 1
                fi
            else
                echo -e "$Red Error 404: Database Not Found $Reset"
                sleep 1
            fi
            ;;
            
        5 | "Exit")
            echo "Exiting DBMS..."
            sleep 1
            break
            ;;
            
        *)
            echo -e "$Red Invalid Option $Reset"
            sleep 1
            ;;
    esac
done