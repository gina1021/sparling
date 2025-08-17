from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity, create_access_token, create_refresh_token
from werkzeug.security import generate_password_hash, check_password_hash
from models import db, User, Post, Conversation, Message
from datetime import datetime
import re

# Create blueprints
auth_bp = Blueprint('auth', __name__)
posts_bp = Blueprint('posts', __name__)
boxers_bp = Blueprint('boxers', __name__)
users_bp = Blueprint('users', __name__)

# Validation functions
def validate_sex(sex):
    """Validate sex field"""
    valid_sexes = ['male', 'female', 'other']
    return sex.lower() in valid_sexes if sex else True

def validate_level(level):
    """Validate level field"""
    valid_levels = ['beginner', 'intermediate', 'advanced', 'expert']
    return level.lower() in valid_levels if level else True

def validate_height(height):
    """Validate height field"""
    if height is None:
        return True
    try:
        height_val = float(height)
        return 0 < height_val <= 300  # reasonable height range in cm
    except (ValueError, TypeError):
        return False

def validate_weight_class(weight_class):
    """Validate weight class field"""
    valid_classes = ['strawweight', 'flyweight', 'bantamweight', 'featherweight', 
                     'lightweight', 'welterweight', 'middleweight', 'light_heavyweight', 
                     'heavyweight', 'super_heavyweight']
    return weight_class.lower() in valid_classes if weight_class else True

# Authentication routes
@auth_bp.route('/register', methods=['POST'])
def register():
    """User registration endpoint with enhanced validation"""
    data = request.get_json()
    
    if not data or not all(k in data for k in ('username', 'password')):
        return jsonify({'error': 'Missing required fields: username and password'}), 400
    
    # Validate required fields
    if len(data['username']) < 3 or len(data['username']) > 80:
        return jsonify({'error': 'Username must be between 3 and 80 characters'}), 400
    
    if len(data['password']) < 6:
        return jsonify({'error': 'Password must be at least 6 characters long'}), 400
    
    # Validate optional fields if provided
    if 'sex' in data and data['sex'] and not validate_sex(data['sex']):
        return jsonify({'error': 'Invalid sex value. Must be male, female, or other'}), 400
    
    if 'level' in data and data['level'] and not validate_level(data['level']):
        return jsonify({'error': 'Invalid level value. Must be beginner, intermediate, advanced, or expert'}), 400
    
    if 'height' in data and not validate_height(data['height']):
        return jsonify({'error': 'Height must be a valid number between 0 and 300 cm'}), 400
    
    if 'weight_class' in data and data['weight_class'] and not validate_weight_class(data['weight_class']):
        return jsonify({'error': 'Invalid weight class value'}), 400
    
    # Check if user already exists
    if User.query.filter_by(username=data['username']).first():
        return jsonify({'error': 'Username already exists'}), 409
    
    # Create new user with proper nullable field handling
    user = User(
        username=data['username'],
        weight_class=data.get('weight_class'),
        height=data.get('height'),
        sex=data.get('sex'),
        location_code=data.get('location_code'),
        level=data.get('level'),
        description=data.get('description')
    )
    user.set_password(data['password'])
    
    try:
        db.session.add(user)
        db.session.commit()
        return jsonify({
            'message': 'User created successfully',
            'user': user.to_dict()
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Failed to create user'}), 500

@auth_bp.route('/login', methods=['POST'])
def login():
    """User login endpoint"""
    data = request.get_json()
    
    if not data or not all(k in data for k in ('username', 'password')):
        return jsonify({'error': 'Missing username or password'}), 400
    
    user = User.query.filter_by(username=data['username']).first()
    
    if user and user.check_password(data['password']):
        access_token = create_access_token(identity=str(user.id))
        refresh_token = create_refresh_token(identity=str(user.id))
        return jsonify({
            'access_token': access_token,
            'refresh_token': refresh_token,
            'user': user.to_dict()
        }), 200
    
    return jsonify({'error': 'Invalid username or password'}), 401

@auth_bp.route('/refresh', methods=['POST'])
@jwt_required(refresh=True)
def refresh():
    """Refresh access token endpoint"""
    current_user_id = get_jwt_identity()
    access_token = create_access_token(identity=str(current_user_id))
    return jsonify({'access_token': access_token}), 200

# Posts routes
@posts_bp.route('/', methods=['GET'])
def get_posts():
    """Get all posts with optional filters"""
    # Get filter parameters
    location_code = request.args.get('location_code')
    weight_class = request.args.get('weight_class')
    level = request.args.get('level')
    sex = request.args.get('sex')
    height = request.args.get('height')
    
    # Build query with filters
    query = Post.query.filter_by(is_active=True)
    
    if location_code:
        query = query.filter(Post.location_code == location_code)
    if weight_class:
        query = query.filter(Post.weight_class == weight_class)
    if level:
        query = query.filter(Post.level == level)
    if sex:
        query = query.filter(Post.sex == sex)
    if height:
        try:
            height_val = float(height)
            query = query.filter(Post.height == height_val)
        except (ValueError, TypeError):
            return jsonify({'error': 'Invalid height parameter'}), 400
    
    # Order by creation time (newest first)
    posts = query.order_by(Post.created_at.desc()).all()
    
    return jsonify({
        'posts': [post.to_dict() for post in posts],
        'count': len(posts)
    }), 200

@posts_bp.route('/', methods=['POST'])
@jwt_required()
def create_post():
    """Create a new post"""
    current_user_id = int(get_jwt_identity())
    data = request.get_json()
    
    if not data or 'title' not in data:
        return jsonify({'error': 'Title is required'}), 400
    
    # Validate optional fields if provided
    if 'sex' in data and data['sex'] and not validate_sex(data['sex']):
        return jsonify({'error': 'Invalid sex value. Must be male, female, or other'}), 400
    
    if 'level' in data and data['level'] and not validate_level(data['level']):
        return jsonify({'error': 'Invalid level value. Must be beginner, intermediate, advanced, or expert'}), 400
    
    if 'height' in data and not validate_height(data['height']):
        return jsonify({'error': 'Height must be a valid number between 0 and 300 cm'}), 400
    
    if 'weight_class' in data and data['weight_class'] and not validate_weight_class(data['weight_class']):
        return jsonify({'error': 'Invalid weight class value'}), 400
    
    # Create new post
    post = Post(
        title=data['title'],
        content=data.get('content'),
        user_id=current_user_id,
        location_code=data.get('location_code'),
        time=data.get('time', datetime.utcnow()),
        weight_class=data.get('weight_class'),
        level=data.get('level'),
        sex=data.get('sex'),
        height=data.get('height')
    )
    
    try:
        db.session.add(post)
        db.session.commit()
        return jsonify({
            'message': 'Post created successfully',
            'post': post.to_dict()
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Failed to create post'}), 500

@posts_bp.route('/<int:post_id>', methods=['GET'])
def get_post(post_id):
    """Get a specific post by ID"""
    post = Post.query.filter_by(id=post_id, is_active=True).first()
    
    if not post:
        return jsonify({'error': 'Post not found'}), 404
    
    return jsonify({'post': post.to_dict()}), 200

# Boxers routes (users with boxing profiles)
@boxers_bp.route('/', methods=['GET'])
def get_boxers():
    """Get all boxers with optional filters"""
    # Get filter parameters
    location_code = request.args.get('location_code')
    weight_class = request.args.get('weight_class')
    level = request.args.get('level')
    sex = request.args.get('sex')
    height = request.args.get('height')
    
    # Build query with filters
    query = User.query.filter_by(is_active=True)
    
    if location_code:
        query = query.filter(User.location_code == location_code)
    if weight_class:
        query = query.filter(User.weight_class == weight_class)
    if level:
        query = query.filter(User.level == level)
    if sex:
        query = query.filter(User.sex == sex)
    if height:
        try:
            height_val = float(height)
            query = query.filter(User.height == height_val)
        except (ValueError, TypeError):
            return jsonify({'error': 'Invalid height parameter'}), 400
    
    # Order by username
    boxers = query.order_by(User.username.asc()).all()
    
    return jsonify({
        'boxers': [boxer.to_dict() for boxer in boxers],
        'count': len(boxers)
    }), 200

@boxers_bp.route('/<int:user_id>', methods=['GET'])
def get_boxer(user_id):
    """Get a specific boxer by user ID"""
    boxer = User.query.filter_by(id=user_id, is_active=True).first()
    
    if not boxer:
        return jsonify({'error': 'Boxer not found'}), 404
    
    # Get boxer's posts
    posts = Post.query.filter_by(user_id=user_id, is_active=True).order_by(Post.created_at.desc()).all()
    
    boxer_data = boxer.to_dict()
    boxer_data['posts'] = [post.to_dict() for post in posts]
    boxer_data['post_count'] = len(posts)
    
    return jsonify({'boxer': boxer_data}), 200

# Users routes
@users_bp.route('/<int:user_id>', methods=['PUT'])
@jwt_required()
def update_user_profile(user_id):
    """Update user profile"""
    current_user_id = int(get_jwt_identity())
    
    # Users can only update their own profile
    if current_user_id != user_id:
        return jsonify({'error': 'Unauthorized to update this profile'}), 403
    
    user = User.query.get(user_id)
    if not user:
        return jsonify({'error': 'User not found'}), 404
    
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No data provided'}), 400
    
    # Validate fields if provided
    if 'sex' in data and data['sex'] is not None:
        if not validate_sex(data['sex']):
            return jsonify({'error': 'Invalid sex value. Must be male, female, or other'}), 400
        user.sex = data['sex']
    
    if 'level' in data and data['level'] is not None:
        if not validate_level(data['level']):
            return jsonify({'error': 'Invalid level value. Must be beginner, intermediate, advanced, or expert'}), 400
        user.level = data['level']
    
    if 'height' in data and data['height'] is not None:
        if not validate_height(data['height']):
            return jsonify({'error': 'Height must be a valid number between 0 and 300 cm'}), 400
        user.height = data['height']
    
    if 'weight_class' in data and data['weight_class'] is not None:
        if not validate_weight_class(data['weight_class']):
            return jsonify({'error': 'Invalid weight class value'}), 400
        user.weight_class = data['weight_class']
    
    # Update other nullable fields
    if 'location_code' in data:
        user.location_code = data['location_code']
    if 'description' in data:
        user.description = data['description']
    
    user.updated_at = datetime.utcnow()
    
    try:
        db.session.commit()
        return jsonify({
            'message': 'Profile updated successfully',
            'user': user.to_dict()
        }), 200
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Failed to update profile'}), 500

# Legacy conversation routes (keeping for backward compatibility)
@boxers_bp.route('/conversations', methods=['GET'])
@jwt_required()
def get_conversations():
    """Get all conversations for the current user"""
    current_user_id = int(get_jwt_identity())
    conversations = Conversation.query.filter_by(user_id=current_user_id, is_active=True).order_by(Conversation.updated_at.desc()).all()
    
    return jsonify({
        'conversations': [conv.to_dict() for conv in conversations]
    }), 200

@boxers_bp.route('/conversations', methods=['POST'])
@jwt_required()
def create_conversation():
    """Create a new conversation"""
    current_user_id = int(get_jwt_identity())
    data = request.get_json()
    
    conversation = Conversation(
        user_id=current_user_id,
        title=data.get('title', 'New Conversation')
    )
    
    try:
        db.session.add(conversation)
        db.session.commit()
        return jsonify({
            'message': 'Conversation created successfully',
            'conversation': conversation.to_dict()
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Failed to create conversation'}), 500

@boxers_bp.route('/conversations/<int:conversation_id>/messages', methods=['POST'])
@jwt_required()
def create_message(conversation_id):
    """Create a new message in a conversation"""
    current_user_id = int(get_jwt_identity())
    conversation = Conversation.query.filter_by(
        id=conversation_id, 
        user_id=current_user_id, 
        is_active=True
    ).first()
    
    if not conversation:
        return jsonify({'error': 'Conversation not found'}), 404
    
    data = request.get_json()
    if not data or 'content' not in data or 'role' not in data:
        return jsonify({'error': 'Missing content or role'}), 400
    
    # Validate role
    if data['role'] not in ['user', 'assistant']:
        return jsonify({'error': 'Invalid role. Must be user or assistant'}), 400
    
    # Validate content
    if not data['content'] or len(data['content'].strip()) == 0:
        return jsonify({'error': 'Message content cannot be empty'}), 400
    
    message = Message(
        conversation_id=conversation_id,
        content=data['content'].strip(),
        role=data['role'],
        tokens_used=data.get('tokens_used')
    )
    
    try:
        db.session.add(message)
        conversation.updated_at = datetime.utcnow()
        db.session.commit()
        return jsonify({
            'message': 'Message created successfully',
            'message_data': message.to_dict()
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Failed to create message'}), 500
