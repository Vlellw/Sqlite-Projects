# Football Player Survey

A Python desktop application that matches users with professional football players based on their playing characteristics, preferences and answers to a short questionnaire.

I developed this project independently before taking a university course on databases. It was one of my first experiences working with SQLite and integrating a relational database into a Python application.

The main purpose of the project was to gain practical experience working with databases, graphical user interfaces and application logic within a single program.

## Table of Contents

- [Project Overview](#project-overview)
- [Technologies Used](#technologies-used)
- [Main Features](#main-features)
- [Application Workflow](#application-workflow)
- [Database Integration](#database-integration)
- [Database Structure](#database-structure)
- [SQL Operations](#sql-operations)
- [Matching Algorithm](#matching-algorithm)
- [Graphical User Interface](#graphical-user-interface)
- [Project Structure](#project-structure)
- [Installation and Execution](#installation-and-execution)
- [What I Learned](#what-i-learned)
- [Limitations and Possible Improvements](#limitations-and-possible-improvements)

## Project Overview

The application presents users with seven questions related to football. Each question contains four or five predefined answer options.

Based on the selected answers, the program compares the user's preferences with the characteristics of football players stored in an SQLite database.

After completing the questionnaire, the user is presented with a football player whose characteristics match their answers, together with a photograph and a link to the player's Wikipedia article.

Although the application itself follows a relatively simple idea, developing it allowed me to explore several different areas of software development.

These included:

- Integrating an SQLite database with Python
- Storing and retrieving different types of data
- Working with SQL queries
- Implementing user registration and login functionality
- Developing a graphical user interface
- Processing and comparing data using Python
- Retrieving and displaying images stored in a database
- Connecting user interactions with application logic

## Technologies Used

| Technology | Purpose |
| --- | --- |
| Python | Main programming language and application logic |
| SQLite | Local relational database |
| SQL | Database queries and data manipulation |
| sqlite3 | Communication between Python and SQLite |
| PyQt5 | Development of the graphical user interface |
| Qt Designer | Graphical interface design, if used during development |
| QPixmap | Loading and displaying images |

The application runs locally and does not require an external database server.

Python's built-in `sqlite3` module provides the connection between the application and the SQLite database.

## Main Features

### User Registration and Login

The application includes a registration and login window presented before the questionnaire begins.

Users can:

- Register a new account
- Enter their existing login credentials
- Access the questionnaire after successful authentication
- Return to the application window by cancelling the login process

Registration information is stored in the local SQLite database.

The authentication functionality was implemented as an early exercise in database interaction and has several security limitations described later in this document.

### Interactive Questionnaire

The questionnaire consists of seven questions covering different aspects of a football player's characteristics and preferences.

| Question | Subject | Answer options |
| --- | --- | ---: |
| 1 | Strongest playing quality | 5 |
| 2 | Preferred foot | 4 |
| 3 | Frequency of playing football | 4 |
| 4 | Heading ability | 4 |
| 5 | Preferred competition or trophy | 4 |
| 6 | Favourite playing position | 4 |
| 7 | Main priority during a match | 4 |

There are 29 individual answer options distributed across the seven questions.

Each question is represented by a separate group of radio buttons. Users can select one answer per question.

Questions become available sequentially, allowing the application to guide the user through the questionnaire.

### Football Player Matching

The application compares selected answers with predefined characteristics associated with football players.

The original implementation contains 18 football players, including players representing different positions and playing styles.

Examples include:

- Lionel Messi
- Cristiano Ronaldo
- Kylian Mbappé
- Mohamed Salah
- Kevin De Bruyne
- Federico Valverde
- Virgil van Dijk
- Manuel Neuer
- Alisson Becker

Each player is assigned a score based on the number of matching characteristics.

The intended result is the player with the highest matching score.

### Result Presentation

After the questionnaire is completed, the application displays:

- The selected football player's name
- A photograph retrieved from the SQLite database
- A clickable link to the player's Wikipedia article

This functionality allowed me to work with multiple types of information stored within the same database, including textual information, external links and binary image data.

## Application Workflow

The following diagram illustrates the main application workflow.

```mermaid
flowchart TD
    A[Start application] --> B[Load player data from SQLite]
    B --> C[Display application window]
    C --> D[Open registration and login window]
    D --> E{User action}

    E -->|Register| F[Store registration data]
    E -->|Login| G[Check login credentials]
    E -->|Cancel| C

    G --> H{Credentials accepted?}
    H -->|No| D
    H -->|Yes| I[Start questionnaire]
    F --> I

    I --> J[Collect selected answers]
    J --> K{All questions completed?}

    K -->|No| J
    K -->|Yes| L[Compare answers with player characteristics]

    L --> M[Calculate matching scores]
    M --> N[Select football player]
    N --> O[Display name, photograph and Wikipedia link]
```

The application loads football player information from the database during initialisation.

Once the user completes the questionnaire, the matching process is performed in Python using the information retrieved from SQLite.

## Database Integration

One of the main technical aspects of this project was establishing communication between a Python application and a relational database.

Instead of storing all player characteristics, photographs and biography links directly in the Python source code, I used an SQLite database to store and retrieve this information.

The database is stored locally in the following file.

```text
Quize1_bd.sqlite
```

The application connects to the database using Python's built-in `sqlite3` module.

```python
import sqlite3

con = sqlite3.connect("Quize1_bd.sqlite")
cur = con.cursor()
```

The database connection allows the application to execute SQL statements and retrieve their results.

The original implementation uses several database operations throughout the program.

| Operation | Purpose |
| --- | --- |
| `sqlite3.connect()` | Establish a connection to the database |
| `cursor()` | Create a cursor for executing SQL statements |
| `execute()` | Execute an SQL statement |
| `fetchall()` | Retrieve all returned records |
| `commit()` | Save changes made to the database |
| `close()` | Close a cursor or database connection |
| `SELECT` | Retrieve existing information |
| `INSERT INTO` | Store new registration information |

The project provided practical experience working with both reading and writing operations in SQLite.

## Database Structure

The application interacts with two main database tables.

| Table | Purpose |
| --- | --- |
| `players` | Stores football player characteristics, biography links and photographs |
| `registration` | Stores user registration information |

The following sections describe the database fields accessed by the Python application.

### Players Table

The `players` table contains information required for comparing football players and displaying questionnaire results.

| Column | Data representation | Description |
| --- | --- | --- |
| `qualities` | Text | Characteristics associated with a football player |
| `biography` | Text | Link to the player's Wikipedia article |
| `photo` | Binary image data | Photograph displayed in the application |

The application retrieves these fields when it starts and stores their values in Python data structures.

Player names are maintained separately in a Python dictionary in the original implementation.

### Registration Table

The `registration` table is used to store and retrieve information associated with user accounts.

| Column | Data representation | Description |
| --- | --- | --- |
| `logins` | Text | Registered username |
| `passwords` | Text | Password used by the original login implementation |

The application inserts new records when users register and retrieves existing records when users attempt to log in.

The current implementation stores passwords in plain text. This is a limitation of the original project and makes it unsuitable for storing real user credentials.

### Database and Application Relationship

```mermaid
flowchart TD
    A[Python application] --> B[sqlite3 module]
    B --> C[(SQLite database)]

    C --> D[players]
    C --> E[registration]

    D --> F[Player characteristics]
    D --> G[Biography links]
    D --> H[Photographs]

    E --> I[Registration information]

    F --> J[Matching algorithm]
    G --> K[Result interface]
    H --> K

    J --> K
    I --> L[Login verification]
```

The two tables serve separate purposes within the application.

Player information is used by the matching algorithm and result interface, while registration information is used by the login functionality.

## SQL Operations

### Retrieving Player Characteristics

The application retrieves football player characteristics using a `SELECT` query.

```sql
SELECT qualities
FROM players;
```

The query is executed from Python using the database cursor.

```python
result = cur.execute(
    "SELECT qualities FROM players"
).fetchall()
```

The returned records are processed and stored in Python lists and dictionaries.

These characteristics are later compared with the answers selected by the user.

### Retrieving Biography Links

Wikipedia links are retrieved separately from the same database table.

```sql
SELECT biography
FROM players;
```

The retrieved links are associated with football players and displayed through a clickable interface element when the questionnaire is completed.

### Retrieving Photographs

The application also retrieves image data directly from SQLite.

```sql
SELECT photo
FROM players;
```

The returned binary data is loaded into a `QPixmap` object and displayed in the graphical interface.

An example of the image-loading process is shown below.

```python
self.pixmap.loadFromData(q4[m1])
self.label_result3.setPixmap(self.pixmap)
```

Working with photographs gave me experience handling binary data in addition to standard numerical and textual database records.

### Registering a New User

When a user registers, the application inserts a new record into the registration table.

The operation follows the SQL structure shown below.

```sql
INSERT INTO registration (logins, passwords)
VALUES (?, ?);
```

The original application constructs this statement using Python string formatting.

A parameterised query would be a more appropriate implementation for handling user input. Passwords should also be securely hashed before being stored.

An improved database insertion example would be:

```python
cur.execute(
    """
    INSERT INTO registration (logins, passwords)
    VALUES (?, ?)
    """,
    (username, password_hash)
)

con.commit()
```

This example illustrates a proposed improvement to the original implementation.

### Retrieving Registration Information

The original login implementation retrieves all records from the registration table.

```sql
SELECT *
FROM registration;
```

The returned records are then checked in Python against the information entered by the user.

A more efficient implementation would retrieve only the account associated with the submitted username.

```sql
SELECT passwords
FROM registration
WHERE logins = ?;
```

The application could then verify the submitted password against the stored password hash using a suitable password-hashing library.

## Matching Algorithm

The matching algorithm is implemented in Python using dictionaries, lists, loops and conditional statements.

Each football player is initially assigned a score of zero.

A simplified representation of the scoring dictionary is shown below.

```python
player_scores = {
    "Lionel Messi": 0,
    "Cristiano Ronaldo": 0,
    "Mbappe": 0,
    "Salah": 0,
    "De Bruyne": 0,
    "Neuer": 0
}
```

The actual implementation contains 18 football players.

### Step 1. Retrieving Player Information

At the beginning of the program, the application retrieves player characteristics, photographs and biography links from the SQLite database.

This information is organised into Python dictionaries, allowing the application to associate each football player with their corresponding data.

### Step 2. Collecting User Answers

Each selected answer is added to a list during the questionnaire.

An example set of answers might look like this:

```python
answers = [
    "dribbling",
    "left",
    "regularly",
    "I try not to play",
    "World Cup",
    "striker",
    "score the goal"
]
```

### Step 3. Comparing Characteristics

The application iterates through the selected answers and compares them with the characteristics associated with each football player.

Whenever a matching characteristic is found, the corresponding player's score is increased.

The following simplified example illustrates the intended scoring logic.

```python
for answer in answers:
    for player in player_scores:
        if answer in player_qualities[player]:
            player_scores[player] += 1
```

### Step 4. Selecting the Best Match

After processing the answers, the application attempts to identify the football player with the highest matching score.

An example of the intended result is shown below.

| Football player | Matching score |
| --- | ---: |
| Lionel Messi | 6 |
| Mohamed Salah | 5 |
| Kylian Mbappé | 4 |
| Cristiano Ronaldo | 3 |
| Kevin De Bruyne | 3 |
| Manuel Neuer | 1 |

In this illustrative example, Lionel Messi would be selected because he has the highest number of matching characteristics.

A simplified implementation of the intended selection logic would be:

```python
best_match = max(
    player_scores,
    key=player_scores.get
)
```

The original implementation uses a manual comparison loop. Its limitations are discussed in the final section.

The matching system is based on predefined rules and characteristic comparisons. It does not involve machine learning or statistical prediction.

## Graphical User Interface

The graphical user interface was developed using PyQt5.

The application consists of a main window containing the questionnaire and an additional dialog window responsible for registration and login.

### Main Interface Components

| Component | Purpose |
| --- | --- |
| `QMainWindow` | Main application window |
| `QWidget` | Container for interface elements |
| `QLabel` | Questions, instructions and results |
| `QRadioButton` | Selectable questionnaire answers |
| `QButtonGroup` | Grouping mutually exclusive answer options |
| `QPushButton` | Starting the questionnaire and handling user actions |
| `QDialog` | Registration and login window |
| `QLineEdit` | Username and password input |
| `QVBoxLayout` | Arrangement of login interface elements |
| `QPixmap` | Displaying football player photographs |

### Event-Driven Programming

The application uses PyQt5 signals and slots to respond to user interactions.

For example, pressing the start button opens the registration and login dialog.

```python
self.pushButton.clicked.connect(self.show_dialog)
```

Selecting an answer activates the next stage of the questionnaire.

```python
self.radioButton.clicked.connect(
    self.second_question
)
```

This approach allowed me to control the application workflow through user actions and changes in interface state.

### Sequential Question Processing

At the beginning of the questionnaire, answer options are disabled.

After successful login or registration, the first group of radio buttons becomes available.

Once the user selects an answer:

1. The selected answer is recorded.
2. The current question is disabled.
3. The next question becomes available.
4. The application waits for another user interaction.

After the final answer is selected, the application calculates and displays the result.

## Project Structure

| File | Description |
| --- | --- |
| `vlad_programm.py` | Main Python application containing the graphical interface, database interaction and matching logic |
| `Quize1_bd.sqlite` | SQLite database containing player information and registration records |
| `README.md` | Project documentation |

The Python application and SQLite database should be located in the same working directory when running the program.

## Installation and Execution

### Requirements

The application requires:

- Python 3
- PyQt5
- SQLite support through Python's built-in `sqlite3` module
- The original SQLite database file

### 1. Download the Project

Clone or download the repository and navigate to the directory containing the football survey project.

### 2. Create a Virtual Environment

Creating a virtual environment is optional but recommended.

```bash
python -m venv .venv
```

Activate the virtual environment on Windows:

```powershell
.venv\Scripts\Activate.ps1
```

On Linux or macOS:

```bash
source .venv/bin/activate
```

### 3. Install Dependencies

Install PyQt5 using pip.

```bash
python -m pip install PyQt5
```

The `sqlite3` module is included in standard Python installations with SQLite support and does not normally require a separate installation.

### 4. Verify the Database Location

Make sure that the following files are available in the current working directory.

- `vlad_programm.py`
- `Quize1_bd.sqlite`

The application uses a relative path to establish its database connection.

```python
sqlite3.connect("Quize1_bd.sqlite")
```

If the database file is missing or the application is launched from a different working directory, SQLite may create an empty database without the required tables.

### 5. Run the Application

```bash
python vlad_programm.py
```

After launching the application:

1. Click the start button.
2. Register a test account or log in using an existing test account.
3. Complete all seven questions.
4. View the resulting football player.
5. Follow the Wikipedia link to read more about the player.

Use fictional credentials for testing the original application.

## What I Learned

This was one of my first projects where I combined several different technologies within a single application.

Before working on this project, my experience with Python mainly involved programming fundamentals and solving individual programming problems.

Developing the application gave me an opportunity to work with persistent data storage, graphical interfaces and interactions between different components of a program.

### Database Development

Through this project, I gained practical experience in:

- Establishing connections between Python and SQLite
- Executing SQL statements from Python
- Retrieving database records
- Inserting new records into database tables
- Working with database cursors
- Committing database changes
- Processing query results using Python
- Storing and retrieving binary image data
- Maintaining persistent information between application sessions

### Python Programming

The project also allowed me to practise:

- Working with dictionaries and lists
- Iterating through collections of data
- Implementing conditional logic
- Developing a rule-based matching algorithm
- Organising application functionality into methods
- Handling user input
- Working with external Python libraries

### Graphical Application Development

Working with PyQt5 introduced me to:

- Graphical user interface development
- Event-driven programming
- Signals and slots
- Dialog windows
- Radio button groups
- Managing interface states
- Displaying images and external hyperlinks

## Limitations and Possible Improvements

This project was developed during an early stage of my programming experience.

Looking back at the implementation, there are several aspects that I would approach differently with my current knowledge of Python and relational databases.

### 1. Database Security

The original implementation stores passwords in plain text and constructs registration queries using Python string formatting.

I would improve this functionality by introducing:

- Parameterised SQL queries
- Secure password hashing
- Unique username constraints
- Registration input validation
- More reliable credential verification

### 2. Database Structure

The current implementation maintains player names in a Python dictionary while storing their characteristics, photographs and biography links in SQLite.

This creates a dependency between the order of database records and the order of dictionary entries.

I would redesign the player table to include a unique player identifier and player name.

An example of an improved structure is shown below.

```sql
CREATE TABLE players (
    player_id INTEGER PRIMARY KEY,
    player_name TEXT NOT NULL UNIQUE,
    qualities TEXT NOT NULL,
    biography TEXT,
    photo BLOB
);
```

This would allow player information to be retrieved through a single SQL query.

```sql
SELECT
    player_id,
    player_name,
    qualities,
    biography,
    photo
FROM players;
```

It would also make it possible to add new football players without manually modifying the scoring dictionary in the Python source code.

### 3. Database Normalisation

Another possible improvement would be to store individual characteristics in a separate table and create a many-to-many relationship between players and characteristics.

```mermaid
erDiagram
    PLAYERS ||--o{ PLAYER_QUALITIES : has
    QUALITIES ||--o{ PLAYER_QUALITIES : describes

    PLAYERS {
        INTEGER player_id PK
        TEXT player_name
        TEXT biography
        BLOB photo
    }

    QUALITIES {
        INTEGER quality_id PK
        TEXT quality_name
    }

    PLAYER_QUALITIES {
        INTEGER player_id PK, FK
        INTEGER quality_id PK, FK
    }
```

Such a structure would make characteristics easier to manage and allow exact comparisons through SQL queries.

This is a proposed redesign of the original database.

### 4. Matching Algorithm

The original matching implementation could be improved by:

- Correcting the highest-score selection logic
- Removing the duplicate recording of the sixth answer
- Handling situations where multiple players receive the same score
- Comparing individual characteristics instead of relying on substring matching
- Allowing different questions to have different scoring weights
- Displaying a percentage of matching characteristics

### 5. Application Architecture

The original application contains graphical interface code, database operations and matching logic within a single Python file.

I would separate these responsibilities into individual modules.

| Proposed module | Responsibility |
| --- | --- |
| `main.py` | Application entry point |
| `database.py` | Database connections and SQL operations |
| `authentication.py` | Registration and login functionality |
| `matching.py` | Questionnaire scoring and player selection |
| `interface.py` | Graphical user interface |

This would make the application easier to maintain, test and extend.

### 6. User Interface

The current application uses fixed positions and dimensions for many interface components.

Possible improvements include:

- Responsive layouts for different screen resolutions
- Consistent interface language
- Improved input validation and error messages
- Support for restarting the questionnaire
- A progress indicator
- More consistent visual styling

## Further Development of My Database Skills

I completed this project before taking a university course on databases at LUT University.

At the time, my main focus was understanding how a Python application could communicate with an SQLite database and use stored information as part of its functionality.

Later, during my university studies, I expanded my knowledge of relational databases through a separate e-commerce database project.

That project allowed me to explore additional database concepts, including:

- Relational database design
- Primary and foreign keys
- Composite primary keys
- Referential integrity
- Data integrity constraints
- Database indexes
- SQL triggers
- Multi-table joins
- Aggregate functions
- Subqueries

Both projects are included in this repository to demonstrate the development of my database programming skills, from integrating SQLite into a Python desktop application to designing and implementing a more structured relational database.

The subsequent university project can be found in the [E-commerce Database](../ecommerce-database/) directory.
