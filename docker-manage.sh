#!/bin/bash

# ==============================================================================
# Docker Master Control - Linux Mint Edition
# Manage, Enter, Log, Monitor, and Clean.
# Enhanced with more awesome features!
# ==============================================================================

# --- Styling ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- Utilities ---

pause() {
    echo ""
    read -p "Press [Enter] to return to menu..."
}

header() {
    clear
    echo -e "${CYAN}=================================================${NC}"
    echo -e "${BOLD}          SHISHIR DOCKER CONTROL CENTER             ${NC}"
    echo -e "${CYAN}=================================================${NC}"
    echo -e "${MAGENTA}       🚀 Advanced Docker Management Tool 🚀       ${NC}"
    echo -e "${CYAN}=================================================${NC}"
}

log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> docker-manage.log
}

# --- Selection Logic ---

# Helper to pick a container from a numbered list
select_container() {
    # Get all containers (running and stopped)
    # Format: ID|Name|Status
    mapfile -t containers < <(docker ps -a --format "{{.ID}}|{{.Names}}|{{.Status}}")

    if [ ${#containers[@]} -eq 0 ]; then
        echo -e "${RED}No containers found on system.${NC}"
        return 1
    fi

    echo -e "${YELLOW}Available Containers:${NC}"
    echo "-------------------------------------------------"
    printf "%-4s %-15s %-20s %-20s\n" "No." "ID" "Name" "Status"
    echo "-------------------------------------------------"

    i=0
    for line in "${containers[@]}"; do
        # Split string by pipe delimiter
        IFS='|' read -r id name status <<< "$line"
        printf "%-4s %-15s %-20s %-20s\n" "[$i]" "$id" "${name:0:20}" "${status:0:20}"
        i=$((i+1))
    done
    echo ""
    read -p "Select container number: " choice

    # Validate input
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 0 ] && [ "$choice" -lt "${#containers[@]}" ]; then
        selected_line="${containers[$choice]}"
        IFS='|' read -r selected_id selected_name selected_status <<< "$selected_line"
        return 0
    else
        echo -e "${RED}Invalid selection.${NC}"
        return 1
    fi
}

select_image() {
    mapfile -t images < <(docker images --format "{{.Repository}}:{{.Tag}}|{{.ID}}|{{.Size}}")

    if [ ${#images[@]} -eq 0 ]; then
        echo -e "${RED}No images found.${NC}"
        return 1
    fi

    echo -e "${YELLOW}Available Images:${NC}"
    echo "-------------------------------------------------"
    printf "%-4s %-30s %-15s %-10s\n" "No." "Name" "ID" "Size"
    echo "-------------------------------------------------"

    i=0
    for line in "${images[@]}"; do
        IFS='|' read -r name id size <<< "$line"
        printf "%-4s %-30s %-15s %-10s\n" "[$i]" "${name:0:30}" "$id" "$size"
        i=$((i+1))
    done
    echo ""
    read -p "Select image number: " choice

    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 0 ] && [ "$choice" -lt "${#images[@]}" ]; then
        selected_line="${images[$choice]}"
        IFS='|' read -r selected_image_name selected_image_id selected_image_size <<< "$selected_line"
        return 0
    else
        echo -e "${RED}Invalid selection.${NC}"
        return 1
    fi
}

# --- Actions ---

enter_container() {
    header
    echo -e "${BLUE}Mode: Enter Container Shell${NC}"
    echo -e "Only running containers can be entered."
    echo ""
    
    # Filter only running containers for this action
    mapfile -t containers < <(docker ps --format "{{.ID}}|{{.Names}}|{{.Status}}")
    
    # (Re-using logic slightly modified for running only)
    if [ ${#containers[@]} -eq 0 ]; then
        echo -e "${RED}No RUNNING containers found.${NC}"
        pause
        return
    fi

    # Display list
    i=0
    for line in "${containers[@]}"; do
        IFS='|' read -r id name status <<< "$line"
        echo -e "[$i] $name ($status)"
        i=$((i+1))
    done

    echo ""
    read -p "Container to enter: " choice

    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 0 ] && [ "$choice" -lt "${#containers[@]}" ]; then
        line="${containers[$choice]}"
        IFS='|' read -r t_id t_name t_stat <<< "$line"
        
        echo -e "${GREEN}Entering $t_name... (Type 'exit' to return)${NC}"
        sleep 1
        clear
        # Try bash, fall back to sh
        docker exec -it "$t_id" /bin/bash || docker exec -it "$t_id" /bin/sh
    else
        echo -e "${RED}Invalid selection.${NC}"
        pause
    fi
}

view_logs() {
    header
    echo -e "${BLUE}Mode: View Logs (Live)${NC}"
    if select_container; then
        echo -e "${GREEN}Streaming logs for $selected_name... (Press Ctrl+C to stop)${NC}"
        echo "-------------------------------------------------"
        # Tail last 100 lines and follow
        docker logs --tail 100 -f "$selected_id"
    else
        pause
    fi
}

inspect_container() {
    header
    echo -e "${BLUE}Mode: Inspect Details (IP, Mounts, Env)${NC}"
    if select_container; then
        echo -e "${YELLOW}--- Network Settings ---${NC}"
        docker inspect --format='IP Address: {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$selected_id"
        
        echo -e "\n${YELLOW}--- Mounts/Volumes ---${NC}"
        docker inspect --format='{{range .Mounts}}Source: {{.Source}} -> Target: {{.Destination}}{{println}}{{end}}' "$selected_id"
        
        echo -e "\n${YELLOW}--- State ---${NC}"
        docker inspect --format='State: {{.State.Status}} | Started: {{.State.StartedAt}}' "$selected_id"
        pause
    fi
}

live_stats() {
    # No header needed, docker stats clears screen itself
    echo -e "${GREEN}Loading Live Resource Usage... (Press Ctrl+C to exit)${NC}"
    docker stats --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"
}

super_clean() {
    header
    echo -e "${RED}${BOLD}!!! WARNING: SUPER CLEAN PROTOCOL !!!${NC}"
    echo -e "${YELLOW}You are about to delete:${NC}"
    echo -e "  - All Containers (Running & Stopped)"
    echo -e "  - All Images"
    echo -e "  - All Networks"
    echo -e "  - All Volumes (Database data will be lost!)"
    echo ""
    read -p "Type 'DELETE' to confirm: " confirm

    if [ "$confirm" == "DELETE" ]; then
        echo -e "${RED}Stopping all containers...${NC}"
        docker stop $(docker ps -aq) 2>/dev/null
        echo -e "${RED}Removing all containers...${NC}"
        docker rm $(docker ps -aq) 2>/dev/null
        echo -e "${RED}Pruning system (volumes included)...${NC}"
        docker system prune -a --volumes -f
        echo -e "${GREEN}System Cleaned.${NC}"
        log_action "Super clean performed"
    else
        echo -e "${GREEN}Cancelled.${NC}"
    fi
    pause
}

start_container() {
    header
    echo -e "${GREEN}Mode: Start Container${NC}"
    if select_container; then
        echo -e "${GREEN}Starting $selected_name...${NC}"
        docker start "$selected_id"
        echo -e "${GREEN}Container started.${NC}"
        log_action "Started container $selected_name"
    fi
    pause
}

stop_container() {
    header
    echo -e "${RED}Mode: Stop Container${NC}"
    if select_container; then
        echo -e "${RED}Stopping $selected_name...${NC}"
        docker stop "$selected_id"
        echo -e "${GREEN}Container stopped.${NC}"
        log_action "Stopped container $selected_name"
    fi
    pause
}

restart_container() {
    header
    echo -e "${YELLOW}Mode: Restart Container${NC}"
    if select_container; then
        echo -e "${YELLOW}Restarting $selected_name...${NC}"
        docker restart "$selected_id"
        echo -e "${GREEN}Container restarted.${NC}"
        log_action "Restarted container $selected_name"
    fi
    pause
}

remove_container() {
    header
    echo -e "${RED}Mode: Remove Container${NC}"
    if select_container; then
        echo -e "${RED}Removing $selected_name...${NC}"
        docker rm "$selected_id"
        echo -e "${GREEN}Container removed.${NC}"
        log_action "Removed container $selected_name"
    fi
    pause
}

pull_image() {
    header
    echo -e "${BLUE}Mode: Pull Image${NC}"
    read -p "Enter image name (e.g., ubuntu:latest): " image_name
    if [ -n "$image_name" ]; then
        echo -e "${GREEN}Pulling $image_name...${NC}"
        docker pull "$image_name"
        echo -e "${GREEN}Image pulled.${NC}"
        log_action "Pulled image $image_name"
    else
        echo -e "${RED}No image name provided.${NC}"
    fi
    pause
}

run_container() {
    header
    echo -e "${BLUE}Mode: Run Container${NC}"
    read -p "Enter image name: " image_name
    read -p "Enter container name (optional): " container_name
    read -p "Enter command (optional, default /bin/bash): " command
    command=${command:-/bin/bash}
    if [ -n "$image_name" ]; then
        echo -e "${GREEN}Running container from $image_name...${NC}"
        if [ -n "$container_name" ]; then
            docker run -it --name "$container_name" "$image_name" "$command"
        else
            docker run -it "$image_name" "$command"
        fi
        log_action "Ran container from $image_name"
    else
        echo -e "${RED}No image name provided.${NC}"
    fi
    pause
}

list_images() {
    header
    echo -e "${BLUE}Mode: List Images${NC}"
    docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}"
    pause
}

remove_image() {
    header
    echo -e "${RED}Mode: Remove Image${NC}"
    if select_image; then
        echo -e "${RED}Removing $selected_image_name...${NC}"
        docker rmi "$selected_image_id"
        echo -e "${GREEN}Image removed.${NC}"
        log_action "Removed image $selected_image_name"
    fi
    pause
}

search_images() {
    header
    echo -e "${BLUE}Mode: Search Images${NC}"
    read -p "Enter search term: " term
    if [ -n "$term" ]; then
        docker search "$term" --format "table {{.Name}}\t{{.Description}}\t{{.StarCount}}"
    else
        echo -e "${RED}No search term provided.${NC}"
    fi
    pause
}

manage_networks() {
    header
    echo -e "${BLUE}Mode: Manage Networks${NC}"
    echo "1) List Networks"
    echo "2) Create Network"
    echo "3) Remove Network"
    read -p "Choose: " choice
    case $choice in
        1) docker network ls ;;
        2) read -p "Network name: " name; docker network create "$name" ;;
        3) read -p "Network name: " name; docker network rm "$name" ;;
        *) echo "Invalid" ;;
    esac
    pause
}

manage_volumes() {
    header
    echo -e "${BLUE}Mode: Manage Volumes${NC}"
    echo "1) List Volumes"
    echo "2) Create Volume"
    echo "3) Remove Volume"
    read -p "Choose: " choice
    case $choice in
        1) docker volume ls ;;
        2) read -p "Volume name: " name; docker volume create "$name" ;;
        3) read -p "Volume name: " name; docker volume rm "$name" ;;
        *) echo "Invalid" ;;
    esac
    pause
}

help_menu() {
    header
    echo -e "${CYAN}Help: Docker Control Center${NC}"
    echo "1. List Containers: Show all containers with status"
    echo "2. Live Stats: Monitor CPU/RAM usage"
    echo "3. Enter Shell: Access container terminal"
    echo "4. View Logs: Stream container logs"
    echo "5. Inspect: View container details"
    echo "6. Start Container: Start a stopped container"
    echo "7. Stop Container: Stop a running container"
    echo "8. Restart Container: Restart a container"
    echo "9. Super Clean: Remove all Docker resources"
    echo "10. Remove Container: Delete a specific container"
    echo "11. Pull Image: Download an image"
    echo "12. Run Container: Create and run a new container"
    echo "13. List Images: Show all images"
    echo "14. Remove Image: Delete an image"
    echo "15. Search Images: Search Docker Hub"
    echo "16. Manage Networks: List/Create/Remove networks"
    echo "17. Manage Volumes: List/Create/Remove volumes"
    echo "H. Help: This menu"
    echo "0. Exit"
    pause
}

# --- Main Loop ---

while true; do
    header
    echo -e "1) ${GREEN}List All Containers${NC} (Status check)"
    echo -e "2) ${GREEN}Live Resource Stats${NC} (CPU/RAM Usage)"
    echo "---------------------------------"
    echo -e "3) ${BLUE}Enter Container Shell${NC} (Terminal access)"
    echo -e "4) ${BLUE}View Live Logs${NC} (Debug apps)"
    echo -e "5) ${BLUE}Inspect Details${NC} (IPs & Volumes)"
    echo -e "6) ${GREEN}Start Container${NC}"
    echo -e "7) ${RED}Stop Container${NC}"
    echo -e "8) ${YELLOW}Restart Container${NC}"
    echo -e "10) ${RED}Remove Container${NC}"
    echo "---------------------------------"
    echo -e "11) ${BLUE}Pull Image${NC}"
    echo -e "12) ${BLUE}Run Container${NC}"
    echo -e "13) ${BLUE}List Images${NC}"
    echo -e "14) ${RED}Remove Image${NC}"
    echo -e "15) ${BLUE}Search Images${NC}"
    echo -e "16) ${BLUE}Manage Networks${NC}"
    echo -e "17) ${BLUE}Manage Volumes${NC}"
    echo "---------------------------------"
    echo -e "9) ${RED}SUPER CLEAN${NC} (Delete Everything)"
    echo -e "H) ${CYAN}Help${NC}"
    echo -e "0) Exit"
    echo ""
    read -p "Choose command: " opt

    case $opt in
        1) 
            header
            docker ps -a --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Image}}"
            pause 
            ;;
        2) live_stats ;;
        3) enter_container ;;
        4) view_logs ;;
        5) inspect_container ;;
        6) start_container ;;
        7) stop_container ;;
        8) restart_container ;;
        9) super_clean ;;
        10) remove_container ;;
        11) pull_image ;;
        12) run_container ;;
        13) list_images ;;
        14) remove_image ;;
        15) search_images ;;
        16) manage_networks ;;
        17) manage_volumes ;;
        H|h) help_menu ;;
        0) echo "Bye!"; exit 0 ;;
        *) echo "Invalid option"; sleep 1 ;;
    esac
done