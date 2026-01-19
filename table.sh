#!/bin/bash
checkDataType() {
    local data=$1
    local type=$2
    
    if [[ "$type" == "int" ]]; then
        if [[ "$data" =~ ^[0-9]+$ ]]; then 
            return 0
        else 
            return 1
        fi
    elif [[ "$type" == "string" ]]; then
        return 0
    fi
    
    return 1
}

tableMenu=(
    "CreateTable" 
    "ListTables" 
    "DropTable" 
    "InsertIntoTable" 
    "SelectFromTable" 
    "DeleteFromTable" 
    "UpdateTable" 
    "BackToMainMenu"
)

select opt in "${tableMenu[@]}"
do
    if [[ ! -d ~/.DBMS/"$DB_NAME" ]]; then
        echo -e "\n$Red FATAL ERROR: Database '$DB_NAME' was deleted externally! $Reset"
        sleep 1
        break
    fi

    case $REPLY in
    
        1 | "CreateTable")
            echo "Your Choice is CreateTable ......."
            
            read -r -p "Enter Table Name: " tableName
            
            if [[ "$tableName" == [0-9]* ]]; then
                echo -e "$Red Error: Table name cannot start with a number $Reset"
                sleep 1
                continue
            fi

            if [[ ! "$tableName" =~ ^[a-zA-Z0-9_]+$ ]]; then
                echo -e "$Red Error: Invalid Table Name (Special Chars) $Reset"
                sleep 1
                continue
            fi

            if [[ -f "$tableName" ]]; then
                echo -e "$Red Error: Table Already Exists $Reset"
                sleep 1
            else
                read -r -p "Enter Number of Columns: " colNum

                if ! [[ "$colNum" =~ ^[0-9]+$ ]]; then
                    echo -e "$Red Error: Invalid number $Reset"
                    sleep 1
                    continue
                fi
                
                metaData=""
                primaryKeySet=0
                
                for ((i=1; i<=colNum; i++))
                do
                    read -r -p "Enter Name of Column $i: " colName
                    
                    echo "Select Type for $colName:"
                    select type in "int" "string"
                    do
                        case $type in 
                            "int"|"string" ) 
                                break
                                ;; 
                            * ) 
                                echo "Invalid Type"
                                ;; 
                        esac
                    done
                    
                    if [[ $primaryKeySet -eq 0 ]]; then
                        read -r -p "Is this the Primary Key? (y/n): " isPK
                        
                        if [[ "$isPK" =~ ^[yY]$ ]]; then
                            metaData+="$colName:$type:PK"
                            primaryKeySet=1
                        else
                            metaData+="$colName:$type"
                        fi
                    else
                        metaData+="$colName:$type"
                    fi
                    
                    if [[ $i -ne $colNum ]]; then 
                        metaData+=$'\n'
                    fi
                done
                
                touch "$tableName"
                echo "$metaData" > ".$tableName"
                
                echo -e "$Green Table Created Successfully $Reset"
                sleep 1
            fi
            ;;
            
        2 | "ListTables")
            echo "Your Choice is ListTables ......."
            echo "Tables in Database '$DB_NAME':"
            
            ls -p | grep -v / | grep -v "^\."
            
            if [[ $? -ne 0 ]]; then
                echo -e "$Red Error: Cannot list tables $Reset"
            fi
            sleep 1
            ;;
            
        3 | "DropTable")
            echo "Your Choice is DropTable ......."
            
            read -r -p "Enter Table Name to Drop: " tableName
            
            if [[ -f "$tableName" ]]; then
                rm "$tableName"
                rm ".$tableName" 2>/dev/null
                
                echo -e "$Green Table Dropped Successfully $Reset"
                sleep 1
            else
                echo -e "$Red Error 404: Table Not Found $Reset"
                sleep 1
            fi
            ;;
            
        4 | "InsertIntoTable")
            echo "Your Choice is InsertIntoTable ......."
            
            read -r -p "Enter Table Name: " tableName
            
            if [[ ! -f "$tableName" ]]; then
                echo -e "$Red Error 404: Table Not Found $Reset"
                sleep 1
                continue
            fi
            
            if [[ ! -f ".$tableName" ]]; then
                echo -e "$Red Error: Metadata file missing $Reset"
                sleep 1
                continue
            fi
            
            colsNum=$(wc -l < ".$tableName")
            row=""
            validRow=1
            
            for ((i=1; i<=colsNum; i++))
            do
                colLine=$(sed -n "${i}p" ".$tableName")
                colName=$(echo "$colLine" | cut -d: -f1)
                colType=$(echo "$colLine" | cut -d: -f2)
                colKey=$(echo "$colLine" | cut -d: -f3)
                
                read -r -p "Enter value for $colName ($colType): " value
                
                if ! checkDataType "$value" "$colType"; then
                    echo -e "$Red Error: Value ($value) does not match type ($colType) $Reset"
                    validRow=0
                    sleep 1
                    break
                fi
                
                if [[ "$colKey" == "PK" ]]; then
                    if [[ ! -f "$tableName" ]]; then
                        echo -e "$Red Error 404: Table deleted externally! $Reset"
                        validRow=0
                        sleep 1
                        break
                    fi
                    
                    if awk -F: -v val="$value" -v col="$i" \
                        '$col == val {found=1} END {if (found) exit 0; else exit 1}' \
                        "$tableName"; then
                        
                        echo -e "$Red Error: Primary Key $value already exists $Reset"
                        validRow=0
                        sleep 1
                        break
                    fi
                fi
                
                if [[ $i -eq $colsNum ]]; then 
                    row+="$value"
                else 
                    row+="$value:"
                fi
            done
            
            #-------------------------------------------------------------------
            # Insert Row if Valid
            #-------------------------------------------------------------------
            if [[ $validRow -eq 1 ]]; then
                if [[ -f "$tableName" ]]; then
                    echo "$row" >> "$tableName"
                    echo -e "$Green Row Inserted Successfully $Reset"
                    sleep 1
                else
                    echo -e "$Red Error: Table deleted before save! $Reset"
                    sleep 1
                fi
            fi
            ;;
        5 | "SelectFromTable")
            echo "Your Choice is SelectFromTable ......."
            
            read -r -p "Enter Table Name: " tableName
            
            if [[ -f "$tableName" ]]; then
                awk -F: 'BEGIN{printf "| "} {printf "%-20s | ", $1} END{print ""}' \
                    ".$tableName" 2>/dev/null
                    
                if [[ -s "$tableName" ]]; then
                    awk -F: '{
                        printf "| "
                        for(i=1; i<=NF; i++) 
                            printf "%-20s | ", $i
                        print ""
                    }' "$tableName"
                else
                    echo "Table is empty"
                fi
                sleep 1
            else
                echo -e "$Red Error 404: Table Not Found $Reset"
                sleep 1
            fi
            ;;            
        6 | "DeleteFromTable")
            echo "Your Choice is DeleteFromTable ......."
            
            read -r -p "Enter Table Name: " tableName
            
            if [[ ! -f "$tableName" ]]; then
                echo -e "$Red Error 404: Table Not Found $Reset"
                sleep 1
                continue
            fi
            
            read -r -p "Enter Primary Key Value: " pkValue
            
            
            pkCol=$(awk -F: '$3 == "PK" {print NR}' ".$tableName" 2>/dev/null)
            
            if [[ -z "$pkCol" ]]; then
                echo -e "$Red Error: No PK defined $Reset"
                sleep 1
                continue
            fi
            
            if awk -F: -v pk="$pkValue" -v col="$pkCol" \
                '$col == pk {found=1} END {if (found) exit 0; else exit 1}' \
                "$tableName"; then
                
                awk -F: -v pk="$pkValue" -v col="$pkCol" '$col != pk' \
                    "$tableName" > "$tableName.tmp" && \
                    mv "$tableName.tmp" "$tableName"
                
                echo -e "$Green Record Deleted $Reset"
                sleep 1
            else
                echo -e "$Red Error: Record Not Found $Reset"
                sleep 1
            fi
            ;;
        7 | "UpdateTable")
            echo "Your Choice is UpdateTable ......."
            
            read -r -p "Enter Table Name: " tableName
            
            if [[ ! -f "$tableName" ]]; then
                echo -e "$Red Error 404: Table Not Found $Reset"
                sleep 1
                continue
            fi
            
            read -r -p "Enter PK Value to Update: " pkValue
            
            pkCol=$(awk -F: '$3 == "PK" {print NR}' ".$tableName" 2>/dev/null)
            
            if [[ -z "$pkCol" ]]; then
                echo -e "$Red Error: No PK defined $Reset"
                sleep 1
                continue
            fi
            
            if ! awk -F: -v pk="$pkValue" -v col="$pkCol" \
                '$col == pk {found=1} END {if (found) exit 0; else exit 1}' \
                "$tableName"; then
                
                echo -e "$Red Error: Record Not Found $Reset"
                sleep 1
                continue
            fi
            
            echo "Available Columns:"
            awk -F: '{print NR ") " $1}' ".$tableName"
            
            read -r -p "Enter Column Number to Update: " updateCol
            
            totalCols=$(wc -l < ".$tableName")
            if ! [[ "$updateCol" =~ ^[0-9]+$ ]] || [ "$updateCol" -gt "$totalCols" ]; then
                echo -e "$Red Error: Invalid Column Number $Reset"
                sleep 1
                continue
            fi

            colDetails=$(sed -n "${updateCol}p" ".$tableName")
            colName=$(echo "$colDetails" | cut -d: -f1)
            colType=$(echo "$colDetails" | cut -d: -f2)
            colKey=$(echo "$colDetails" | cut -d: -f3)
            
            if [[ "$colKey" == "PK" ]]; then
                echo -e "$Yellow Warning: Updating PK. Duplicates will be checked. $Reset"
            fi
            
            read -r -p "Enter New Value ($colType): " newValue
            
            if ! checkDataType "$newValue" "$colType"; then
                echo -e "$Red Error: Type Mismatch $Reset"
                sleep 1
                continue
            fi
            
            
            if [[ "$colKey" == "PK" ]]; then
                if awk -F: -v val="$newValue" -v col="$updateCol" \
                    '$col == val {found=1} END {if (found) exit 0; else exit 1}' \
                    "$tableName"; then
                    
                    echo -e "$Red Error: New PK Value exists $Reset"
                    sleep 1
                    continue
                fi
            fi
            
            
            if [[ ! -f "$tableName" ]]; then
                echo -e "$Red Error: Table deleted externally! $Reset"
                sleep 1
                continue
            fi
            
            awk -F: -v pk="$pkValue" -v pkCol="$pkCol" \
                -v updateCol="$updateCol" -v val="$newValue" \
                'BEGIN {OFS=":"} {
                    if ($pkCol == pk) 
                        $updateCol = val
                    print $0
                }' "$tableName" > "$tableName.tmp" && \
                mv "$tableName.tmp" "$tableName"
            
            echo -e "$Green Record Updated $Reset"
            sleep 1
            ;;
        8 | "BackToMainMenu")
            break
            ;;
        *)
            echo -e "$Red Invalid Option $Reset"
            sleep 1
            ;;
    esac
done