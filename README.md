# Docker Manage Script

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub](https://img.shields.io/badge/GitHub-iamtakdir-blue)](https://github.com/iamtakdir)

A powerful and user-friendly Bash script for managing Docker containers, images, networks, and volumes through an interactive menu interface.

## Features

- **Container Management**: List, start, stop, restart, and remove containers
- **Shell Access**: Enter container shells (bash or sh)
- **Logging**: View live logs for debugging
- **Inspection**: Detailed container information (IP, mounts, environment)
- **Resource Monitoring**: Live CPU/RAM usage stats
- **Image Management**: Pull, list, search, and remove Docker images
- **Network & Volume Management**: Create, list, and remove networks and volumes
- **Super Clean**: Comprehensive system cleanup (containers, images, networks, volumes)
- **Interactive Menu**: Colorful, easy-to-use interface
- **Logging**: All actions logged with timestamps

## Prerequisites

- Docker installed and running on your system
- Bash shell

## Installation

1. Clone or download the repository:

   ```bash
   git clone https://github.com/iamtakdir/docker-script.git
   cd docker-script
   ```

2. Make the script executable:

   ```bash
   chmod +x docker-manage.sh
   ```

## Usage

Run the script:

```bash
./docker-manage.sh
```

Navigate through the interactive menu using the numbered options.

### Menu Options

1. **List All Containers** - Display all containers with status
2. **Live Resource Stats** - Monitor CPU and RAM usage
3. **Enter Container Shell** - Access container terminal
4. **View Live Logs** - Stream container logs
5. **Inspect Details** - View container IPs, mounts, and state
6. **Start Container** - Start a stopped container
7. **Stop Container** - Stop a running container
8. **Restart Container** - Restart a container
9. **SUPER CLEAN** - Remove all Docker resources (use with caution!)
10. **Remove Container** - Delete a specific container
11. **Pull Image** - Download a Docker image
12. **Run Container** - Create and run a new container
13. **List Images** - Display all local images
14. **Remove Image** - Delete a Docker image
15. **Search Images** - Search Docker Hub for images
16. **Manage Networks** - List, create, or remove networks
17. **Manage Volumes** - List, create, or remove volumes
H. **Help** - Display help information
18. **Exit** - Quit the script

## Examples

### Starting a Container

1. Run `./docker-manage.sh`
2. Select option 6 (Start Container)
3. Choose the container from the list
4. Container starts automatically

### Pulling an Image

1. Run `./docker-manage.sh`
2. Select option 11 (Pull Image)
3. Enter the image name (e.g., `ubuntu:latest`)
4. Image downloads and is ready to use

## Logging

All actions are logged to `docker-manage.log` in the script directory with timestamps for auditing and debugging.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

**Takdir** - [GitHub](https://github.com/iamtakdir)

## Disclaimer

Use the SUPER CLEAN option with extreme caution as it will delete all Docker resources including volumes with potential data loss.</content>
<parameter name="filePath">/home/shishir/Documents/project/docker-script/README.md
