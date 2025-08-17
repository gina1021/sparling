# Sparling API

A Flask-based backend API for the Sparling app, providing user authentication, conversation management, and messaging capabilities with comprehensive security features.

## Features

- **User Authentication**: Registration, login, and JWT token management
- **Conversation Management**: Create, read, update, and delete conversations
- **Messaging System**: Send and retrieve messages within conversations
- **SQLite Database**: Lightweight database with SQLAlchemy ORM
- **RESTful API**: Clean, RESTful endpoints with proper HTTP status codes
- **JWT Security**: Secure authentication using JSON Web Tokens
- **CORS Support**: Cross-origin resource sharing enabled for frontend integration
- **Enhanced User Profiles**: Comprehensive user information including martial arts details
- **Input Validation**: Robust validation for all user inputs and data fields

## Security Features

✅ **Password Security**: All passwords are hashed using `werkzeug.security.generate_password_hash` and verified with `check_password_hash`

✅ **SQL Injection Prevention**: All database access uses SQLAlchemy ORM to prevent SQL injection attacks

✅ **JWT Authentication**: Protected routes require valid JWT tokens with configurable expiration

✅ **Input Validation**: Comprehensive validation for email format, field values, and data types

✅ **Nullable Field Handling**: All optional fields (weight_class, height, sex, location_code, level, gym, description) are properly handled as nullable

## Project Structure

```
sparling-api/
├── app.py              # Main Flask application
├── config.py           # Configuration settings
├── models.py           # Database models
├── routes.py           # API route definitions
├── requirements.txt    # Python dependencies
├── init_db.py         # Database initialization script
├── .gitignore         # Git ignore file
└── README.md          # This file
```

## Setup Instructions

### Prerequisites

- Python 3.8 or higher
- pip (Python package installer)

### Installation

1. **Clone or navigate to the project directory:**
   ```bash
   cd sparling-api
   ```

2. **Create a virtual environment (recommended):**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Set environment variables (optional):**
   ```bash
   export FLASK_ENV=development
   export SECRET_KEY=your-secret-key-here
   export JWT_SECRET_KEY=your-jwt-secret-key-here
   ```

5. **Initialize the database:**
   ```bash
   python init_db.py
   ```

6. **Run the application:**
   ```bash
   python app.py
   ```

The API will be available at `http://localhost:5000`

## API Endpoints

### Authentication

- `POST /api/auth/register` - User registration with enhanced validation
- `POST /api/auth/login` - User login
- `POST /api/auth/refresh` - Refresh access token
- `GET /api/auth/profile` - Get user profile
- `PUT /api/auth/profile` - Update user profile

### Conversations

- `GET /api/conversations/` - Get all conversations
- `POST /api/conversations/` - Create new conversation
- `GET /api/conversations/{id}` - Get specific conversation
- `PUT /api/conversations/{id}` - Update conversation
- `DELETE /api/conversations/{id}` - Delete conversation

### Messages

- `GET /api/conversations/{id}/messages` - Get messages in conversation
- `POST /api/conversations/{id}/messages` - Create new message

### Utility

- `GET /` - API information
- `GET /health` - Health check

## Database Models

### User
- `id`: Primary key
- `username`: Unique username (3-80 characters)
- `email`: Unique email address (validated format)
- `password_hash`: Hashed password using werkzeug.security
- `first_name`, `last_name`: Optional name fields
- `weight_class`: Optional weight class (e.g., 'lightweight', 'middleweight')
- `height`: Optional height in centimeters (0-300 cm)
- `sex`: Optional sex ('male', 'female', 'other')
- `location_code`: Optional location identifier
- `level`: Optional skill level ('beginner', 'intermediate', 'advanced', 'expert')
- `gym`: Optional gym name
- `description`: Optional user description
- `created_at`, `updated_at`: Timestamps
- `is_active`: Account status

### Conversation
- `id`: Primary key
- `user_id`: Foreign key to User
- `title`: Conversation title
- `created_at`, `updated_at`: Timestamps
- `is_active`: Soft delete flag

### Message
- `id`: Primary key
- `conversation_id`: Foreign key to Conversation
- `content`: Message text (validated for non-empty content)
- `role`: 'user' or 'assistant' (validated)
- `created_at`: Timestamp
- `tokens_used`: Optional token count

## Usage Examples

### User Registration with All Fields
```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "fighter123",
    "email": "fighter@example.com",
    "password": "securepass123",
    "first_name": "John",
    "last_name": "Doe",
    "weight_class": "welterweight",
    "height": 180.5,
    "sex": "male",
    "location_code": "NYC",
    "level": "intermediate",
    "gym": "Elite MMA",
    "description": "Passionate fighter looking to improve skills"
  }'
```

### User Login
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "fighter123",
    "password": "securepass123"
  }'
```

### Update User Profile
```bash
curl -X PUT http://api/auth/profile \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "level": "advanced",
    "gym": "Pro Combat Academy",
    "description": "Advanced fighter with 5+ years experience"
  }'
```

### Create Conversation
```bash
curl -X POST http://localhost:5000/api/conversations/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "title": "Advanced Striking Techniques"
  }'
```

### Send Message
```bash
curl -X POST http://localhost:5000/api/conversations/1/messages \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "content": "I need help with my jab-cross combination. Any tips?",
    "role": "user"
  }'
```

## Validation Rules

### User Registration
- **Username**: 3-80 characters, unique
- **Email**: Valid email format, unique
- **Password**: Minimum 6 characters
- **Height**: 0-300 cm, numeric
- **Sex**: 'male', 'female', or 'other'
- **Level**: 'beginner', 'intermediate', 'advanced', or 'expert'

### Message Creation
- **Content**: Non-empty string
- **Role**: 'user' or 'assistant' only

## Development

### Running in Development Mode
```bash
export FLASK_ENV=development
python app.py
```

### Database Migrations
The app uses Flask-Migrate for database migrations:

```bash
# Initialize migrations (first time only)
flask db init

# Create a new migration
flask db migrate -m "Description of changes"

# Apply migrations
flask db upgrade
```

### Testing
```bash
# Run with test configuration
export FLASK_ENV=testing
python -m pytest
```

## Configuration

The application supports multiple configuration environments:

- **Development**: Debug mode enabled, SQLAlchemy echo on
- **Production**: Debug mode disabled, optimized for production
- **Testing**: In-memory SQLite database for testing

Configuration can be set via environment variables or by modifying `config.py`.

## Security Implementation Details

### Password Hashing
```python
from werkzeug.security import generate_password_hash, check_password_hash

# Hashing password
user.set_password(password)  # Uses generate_password_hash internally

# Verifying password
if user.check_password(password):  # Uses check_password_hash internally
    # Login successful
```

### JWT Authentication
```python
from flask_jwt_extended import jwt_required, get_jwt_identity

@app.route('/protected')
@jwt_required()  # Requires valid JWT token
def protected_route():
    current_user_id = get_jwt_identity()
    # Route logic here
```

### SQL Injection Prevention
```python
# ✅ Safe - Using SQLAlchemy ORM
user = User.query.filter_by(username=username).first()

# ❌ Dangerous - Raw SQL (NOT used in this codebase)
# user = db.execute(f"SELECT * FROM users WHERE username = '{username}'")
```

## Troubleshooting

### Common Issues

1. **Database errors**: Ensure the `sparling.db` file is writable
2. **Import errors**: Verify all dependencies are installed
3. **Port conflicts**: Change the port in `app.py` if 5000 is occupied
4. **CORS issues**: Check the CORS configuration in `app.py`
5. **Validation errors**: Check the validation rules for each field

### Logs
Check the console output for error messages and debugging information.

## Contributing

1. Follow the existing code style
2. Add proper error handling
3. Include docstrings for new functions
4. Test your changes thoroughly
5. Ensure all security requirements are met

## License

This project is part of the Sparling application suite.
