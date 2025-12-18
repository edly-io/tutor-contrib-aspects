#!/usr/bin/env bash
set -e

CONFIG_FILE=$1
shift  # Remove first argument (config file) from $@

echo "Loading demo xAPI data..."
<<<<<<< Updated upstream
xapi-db-load load-db --config_file $1 || { ec=$?; printf '%s\n' "Error loading demo data!" >&2; exit $ec; }
=======

TEMP_CONFIG=""
START_DATE=""
END_DATE=""
COURSE_ID=""

# Parse remaining arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --auto_monthly)
            # Get first day of current month
            START_DATE=$(date +"%Y-%m-01")
            # Get last day of current month
            # This script runs in a Linux container, so we use Linux date command
            # Fallback to python3 if date command doesn't support the needed options
            if command -v python3 &> /dev/null; then
                END_DATE=$(python3 -c "from datetime import datetime; from calendar import monthrange; now = datetime.now(); last_day = monthrange(now.year, now.month)[1]; print(f'{now.year}-{now.month:02d}-{last_day:02d}')")
            else
                # Linux date command - get last day of current month
                END_DATE=$(date -d "$(date +%Y-%m-01) +1 month -1 day" +"%Y-%m-%d")
            fi
            echo "Auto-generating dates for current month: $START_DATE to $END_DATE"
            shift
            ;;
        --start_date)
            START_DATE="$2"
            echo "Setting start_date to: $START_DATE"
            shift 2
            ;;
        --end_date)
            END_DATE="$2"
            echo "Setting end_date to: $END_DATE"
            shift 2
            ;;
        --course_id)
            COURSE_ID="$2"
            echo "Setting course_id to: $COURSE_ID"
            shift 2
            ;;
        *)
            shift
            ;;
    esac
done

# If dates or course_id were specified, create a temporary config file with updated values
if [ -n "$START_DATE" ] || [ -n "$END_DATE" ] || [ -n "$COURSE_ID" ]; then
    TEMP_CONFIG=$(mktemp)
    cp "$CONFIG_FILE" "$TEMP_CONFIG"
    
    # Update dates in the config file using sed
    # Note: This script runs in a Linux container, so we use Linux sed syntax
    if [ -n "$START_DATE" ]; then
        sed -i "s/^start_date:.*/start_date: $START_DATE/" "$TEMP_CONFIG"
    fi
    
    if [ -n "$END_DATE" ]; then
        sed -i "s/^end_date:.*/end_date: $END_DATE/" "$TEMP_CONFIG"
    fi
    
    # Update or add course_id in the config file
    if [ -n "$COURSE_ID" ]; then
        # Check if course_id already exists in the config
        if grep -q "^course_id:" "$TEMP_CONFIG"; then
            # Update existing course_id
            sed -i "s|^course_id:.*|course_id: \"$COURSE_ID\"|" "$TEMP_CONFIG"
        else
            # Add course_id after num_actors line
            sed -i "/^num_actors:/a course_id: \"$COURSE_ID\"" "$TEMP_CONFIG"
        fi
    fi
    
    CONFIG_FILE="$TEMP_CONFIG"
fi

echo "Using config file: $CONFIG_FILE"
cat "$CONFIG_FILE"

xapi-db-load load-db --config_file "$CONFIG_FILE" || { 
    ec=$?; 
    printf '%s\n' "Error loading demo data!" >&2; 
    # Clean up temp file if it was created
    if [ -n "$TEMP_CONFIG" ] && [ -f "$TEMP_CONFIG" ]; then
        rm -f "$TEMP_CONFIG"
    fi
    exit $ec; 
}

# Clean up temp file if it was created
if [ -n "$TEMP_CONFIG" ] && [ -f "$TEMP_CONFIG" ]; then
    rm -f "$TEMP_CONFIG"
fi
>>>>>>> Stashed changes

echo "Done."
