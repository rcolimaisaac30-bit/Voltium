# VOLTIUM Flutter

Aplicación educativa sobre códigos de colores de resistencias eléctricas, traducida de Python/Flet a Flutter.

## Descripción

VOLTIUM es una aplicación móvil educativa que ayuda a los usuarios a aprender el código de colores de las resistencias eléctricas a través de un juego interactivo.

## Project Structure
The project is organized into several directories and files, each serving a specific purpose:

- **lib/**: Contains the main application code.
  - **main.dart**: Entry point of the application.
  - **screens/**: Contains the UI screens of the application.
    - **login_screen.dart**: User authentication interface.
    - **main_screen.dart**: Main interface after login.
    - **game_screen.dart**: Gameplay interface.
    - **help_screen.dart**: Assistance and documentation interface.
  - **models/**: Contains data models.
    - **user_profile.dart**: Represents user data.
    - **game_data.dart**: Represents game-related data.
  - **services/**: Contains service classes for handling business logic.
    - **db_manager.dart**: Manages database operations.
    - **session_manager.dart**: Manages user sessions.
  - **widgets/**: Contains reusable custom widgets.
    - **custom_widgets.dart**: Custom widgets for consistency.
  - **utils/**: Contains utility files.
    - **constants.dart**: Defines constants used throughout the application.

- **assets/**: Contains static assets used in the application.
  - **images/**: Image assets.
  - **data/**: JSON files for user data.

- **android/**: Android-specific configuration and build files.

- **ios/**: iOS-specific configuration and build files.

- **test/**: Contains widget tests for the application.

- **pubspec.yaml**: Configuration file for the Flutter project.

- **.gitignore**: Specifies files and directories to be ignored by version control.

## Setup Instructions
1. Clone the repository to your local machine.
2. Navigate to the project directory.
3. Run `flutter pub get` to install the necessary dependencies.
4. Use `flutter run` to start the application on your desired platform.

## Usage
- Launch the application to access the login screen.
- Enter your credentials to log in.
- Navigate through the main features of the app, including gameplay and help documentation.

## Contributing
Contributions are welcome! Please submit a pull request or open an issue for any enhancements or bug fixes.

## License
This project is licensed under the MIT License. See the LICENSE file for more details.