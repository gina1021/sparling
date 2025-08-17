#!/usr/bin/env python3
"""
Database initialization script for Sparling API
Run this script to create the database tables and optionally add sample data
"""

from flask import Flask
from models import db, User, Post, Conversation, Message
from datetime import datetime
import os

def create_simple_app():
    """Create a simple Flask app for database operations"""
    app = Flask(__name__)
    
    # Basic configuration
    app.config['SECRET_KEY'] = 'dev-secret-key'
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///sparling.db'
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    
    # Initialize database
    db.init_app(app)
    
    return app

def init_database():
    """Initialize the database with tables"""
    app = create_simple_app()
    
    with app.app_context():
        # Create all tables
        db.create_all()
        print("✅ Database tables created successfully!")
        
        # Optionally add sample data
        add_sample_data()
        
        print("🎉 Database initialization complete!")

def add_sample_data():
    """Add sample data to the database"""
    try:
        # Check if sample user already exists
        if User.query.filter_by(username='demo_user').first():
            print("ℹ️  Sample data already exists, skipping...")
            return
        
        # Create sample user with all the new fields
        demo_user = User(
            username='demo_user',
            weight_class='middleweight',
            height=175.0,  # 175 cm
            sex='male',
            location_code='NYC',
            level='intermediate',
            description='A passionate martial arts enthusiast looking to improve skills and connect with others.'
        )
        demo_user.set_password('demo123')
        
        db.session.add(demo_user)
        db.session.commit()
        print("✅ Sample user created: demo_user / demo123")
        print("   - Weight Class: middleweight")
        print("   - Height: 175 cm")
        print("   - Level: intermediate")
        print("   - Location: NYC")
        
        # Create another sample user with different characteristics
        advanced_user = User(
            username='advanced_fighter',
            weight_class='lightweight',
            height=165.0,  # 165 cm
            sex='female',
            location_code='LA',
            level='expert',
            description='Experienced fighter with 10+ years in martial arts, specializing in striking and grappling.'
        )
        advanced_user.set_password('advanced123')
        
        db.session.add(advanced_user)
        db.session.commit()
        print("✅ Advanced user created: advanced_fighter / advanced123")
        print("   - Weight Class: lightweight")
        print("   - Height: 165 cm")
        print("   - Level: expert")
        print("   - Location: LA")
        
        # Create sample posts
        demo_post = Post(
            title='Getting Started with Boxing',
            content='I\'m new to boxing and looking for training partners in NYC. Any beginners want to spar?',
            user_id=demo_user.id,
            location_code='NYC',
            weight_class='middleweight',
            level='beginner',
            sex='male',
            height=175.0
        )
        
        db.session.add(demo_post)
        db.session.commit()
        print("✅ Sample post created for demo_user")
        
        advanced_post = Post(
            title='Advanced Striking Techniques',
            content='Looking for advanced fighters to practice complex combinations. Must be at least intermediate level.',
            user_id=advanced_user.id,
            location_code='LA',
            weight_class='lightweight',
            level='advanced',
            sex='female',
            height=165.0
        )
        
        db.session.add(advanced_post)
        db.session.commit()
        print("✅ Sample post created for advanced_fighter")
        
        # Create sample conversation for demo user
        conversation = Conversation(
            user_id=demo_user.id,
            title='Getting Started with Sparring'
        )
        
        db.session.add(conversation)
        db.session.commit()
        print("✅ Sample conversation created")
        
        # Create sample messages
        messages = [
            Message(
                conversation_id=conversation.id,
                content='Hello! Welcome to Sparling. I can help you with training tips, technique advice, and sparring strategies. What would you like to work on today?',
                role='assistant',
                created_at=datetime.utcnow()
            ),
            Message(
                conversation_id=conversation.id,
                content='Hi! I\'m a middleweight fighter at an intermediate level. I\'ve been training for about 2 years and I\'m looking to improve my striking defense. Any tips?',
                role='user',
                created_at=datetime.utcnow()
            ),
            Message(
                conversation_id=conversation.id,
                content='Great question! For middleweight fighters, footwork is crucial for defense. Focus on staying light on your feet and using angles to avoid direct hits. Also, practice keeping your hands up and using your shoulders to block. What\'s your current training schedule like?',
                role='assistant',
                created_at=datetime.utcnow()
            )
        ]
        
        for message in messages:
            db.session.add(message)
        
        db.session.commit()
        print("✅ Sample messages created")
        
        # Create conversation for advanced user
        advanced_conversation = Conversation(
            user_id=advanced_user.id,
            title='Advanced Technique Discussion'
        )
        
        db.session.add(advanced_conversation)
        db.session.commit()
        
        advanced_messages = [
            Message(
                conversation_id=advanced_conversation.id,
                content='Welcome back! I see you\'re an expert-level fighter. How can I assist with your advanced training needs today?',
                role='assistant',
                created_at=datetime.utcnow()
            ),
            Message(
                conversation_id=advanced_conversation.id,
                content='I\'m working on advanced combinations and want to improve my counter-striking. Any advanced drills you\'d recommend?',
                role='user',
                created_at=datetime.utcnow()
            )
        ]
        
        for message in advanced_messages:
            db.session.add(message)
        
        db.session.commit()
        print("✅ Advanced conversation and messages created")
        
    except Exception as e:
        print(f"⚠️  Warning: Could not create sample data: {e}")
        db.session.rollback()

if __name__ == '__main__':
    print("🚀 Initializing Sparling API database...")
    init_database()
