# Sparling API Documentation

## 📋 개요
Sparling은 복싱 애호가들을 위한 소셜 플랫폼 API입니다. 사용자 인증, 게시물 관리, 대화 기능을 제공합니다.

**Base URL**: `http://localhost:5001`
**Content-Type**: `application/json`

---

## 🔐 인증 (Authentication)

### JWT 토큰 기반 인증
- **Access Token**: 1시간 유효
- **Refresh Token**: 30일 유효
- **Authorization Header**: `Bearer <access_token>`

---

## 📊 데이터베이스 구조

### Users 테이블
```sql
users (
    id INTEGER PRIMARY KEY,
    username VARCHAR(80) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    weight_class VARCHAR(20),
    height FLOAT,  -- cm 단위
    sex VARCHAR(10),  -- 'male', 'female', 'other'
    location_code VARCHAR(10),
    level VARCHAR(20),  -- 'beginner', 'intermediate', 'advanced', 'expert'
    description TEXT,
    created_at DATETIME,
    updated_at DATETIME,
    is_active BOOLEAN DEFAULT TRUE
)
```

### Posts 테이블
```sql
posts (
    id INTEGER PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT,
    user_id INTEGER NOT NULL,
    location_code VARCHAR(10),
    time DATETIME NOT NULL,
    weight_class VARCHAR(20),
    level VARCHAR(20),
    sex VARCHAR(10),
    height FLOAT,
    created_at DATETIME,
    updated_at DATETIME,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(id)
)
```

### Conversations 테이블
```sql
conversations (
    id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    title VARCHAR(200),
    created_at DATETIME,
    updated_at DATETIME,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(id)
)
```

### Messages 테이블
```sql
messages (
    id INTEGER PRIMARY KEY,
    conversation_id INTEGER NOT NULL,
    content TEXT NOT NULL,
    role VARCHAR(20) NOT NULL,  -- 'user' or 'assistant'
    created_at DATETIME,
    tokens_used INTEGER,
    FOREIGN KEY (conversation_id) REFERENCES conversations(id)
)
```

---

## 🚀 API 엔드포인트

### 1. 인증 (Authentication)

#### 1.1 사용자 등록
- **URL**: `POST /api/register`
- **인증**: 불필요
- **Request Body**:
```json
{
    "username": "string (3-80자)",
    "password": "string (최소 6자)",
    "weight_class": "string (optional)",
    "height": "number (optional, 0-300cm)",
    "sex": "string (optional: 'male', 'female', 'other')",
    "location_code": "string (optional)",
    "level": "string (optional: 'beginner', 'intermediate', 'advanced', 'expert')",
    "description": "string (optional)"
}
```
- **Response** (201):
```json
{
    "message": "User created successfully",
    "user": {
        "id": 1,
        "username": "testuser",
        "weight_class": "welterweight",
        "height": 175.5,
        "sex": "male",
        "location_code": "SEOUL",
        "level": "intermediate",
        "description": "복싱 애호가",
        "created_at": "2025-08-16T16:34:37.617969",
        "updated_at": "2025-08-16T16:34:37.617981",
        "is_active": true
    }
}
```

#### 1.2 사용자 로그인
- **URL**: `POST /api/login`
- **인증**: 불필요
- **Request Body**:
```json
{
    "username": "string",
    "password": "string"
}
```
- **Response** (200):
```json
{
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
        "id": 1,
        "username": "testuser",
        "weight_class": "welterweight",
        "height": 175.5,
        "sex": "male",
        "location_code": "SEOUL",
        "level": "intermediate",
        "description": "복싱 애호가",
        "created_at": "2025-08-16T16:34:37.617969",
        "updated_at": "2025-08-16T16:34:37.617981",
        "is_active": true
    }
}
```

#### 1.3 토큰 갱신
- **URL**: `POST /api/refresh`
- **인증**: Refresh Token 필요
- **Headers**: `Authorization: Bearer <refresh_token>`
- **Response** (200):
```json
{
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### 2. 게시물 (Posts)

#### 2.1 게시물 목록 조회
- **URL**: `GET /api/posts/`
- **인증**: 불필요
- **Query Parameters** (모두 optional):
  - `location_code`: string
  - `weight_class`: string
  - `level`: string
  - `sex`: string
  - `height`: number
- **Response** (200):
```json
{
    "posts": [
        {
            "id": 1,
            "title": "복싱 팁 공유",
            "content": "좋은 복싱 팁을 공유합니다...",
            "user_id": 1,
            "location_code": "SEOUL",
            "time": "2025-08-16T16:36:40.835773",
            "weight_class": "welterweight",
            "level": "intermediate",
            "sex": "male",
            "height": 175.5,
            "created_at": "2025-08-16T16:36:40.836883",
            "updated_at": "2025-08-16T16:36:40.836885",
            "is_active": true,
            "user": {
                "id": 1,
                "username": "testuser",
                "weight_class": "welterweight",
                "height": 175.5,
                "sex": "male",
                "location_code": "SEOUL",
                "level": "intermediate",
                "description": "복싱 애호가",
                "created_at": "2025-08-16T16:34:37.617969",
                "updated_at": "2025-08-16T16:34:37.617981",
                "is_active": true
            }
        }
    ],
    "count": 1
}
```

#### 2.2 게시물 작성
- **URL**: `POST /api/posts/`
- **인증**: Access Token 필요
- **Headers**: `Authorization: Bearer <access_token>`
- **Request Body**:
```json
{
    "title": "string (required)",
    "content": "string (optional)",
    "location_code": "string (optional)",
    "time": "string (optional, ISO format)",
    "weight_class": "string (optional)",
    "level": "string (optional)",
    "sex": "string (optional)",
    "height": "number (optional)"
}
```
- **Response** (201):
```json
{
    "message": "Post created successfully",
    "post": {
        "id": 1,
        "title": "복싱 팁 공유",
        "content": "좋은 복싱 팁을 공유합니다...",
        "user_id": 1,
        "location_code": "SEOUL",
        "time": "2025-08-16T16:36:40.835773",
        "weight_class": "welterweight",
        "level": "intermediate",
        "sex": "male",
        "height": 175.5,
        "created_at": "2025-08-16T16:36:40.836883",
        "updated_at": "2025-08-16T16:36:40.836885",
        "is_active": true,
        "user": {
            "id": 1,
            "username": "testuser",
            "weight_class": "welterweight",
            "height": 175.5,
            "sex": "male",
            "location_code": "SEOUL",
            "level": "intermediate",
            "description": "복싱 애호가",
            "created_at": "2025-08-16T16:34:37.617969",
            "updated_at": "2025-08-16T16:34:37.617981",
            "is_active": true
        }
    }
}
```

### 3. 사용자 (Users)

#### 3.1 프로필 업데이트
- **URL**: `PUT /api/users/{user_id}`
- **인증**: Access Token 필요 (본인만 수정 가능)
- **Headers**: `Authorization: Bearer <access_token>`
- **Request Body** (모든 필드 optional):
```json
{
    "weight_class": "string",
    "height": "number",
    "sex": "string",
    "location_code": "string",
    "level": "string",
    "description": "string"
}
```
- **Response** (200):
```json
{
    "message": "Profile updated successfully",
    "user": {
        "id": 1,
        "username": "testuser",
        "weight_class": "welterweight",
        "height": 175.5,
        "sex": "male",
        "location_code": "SEOUL",
        "level": "advanced",
        "description": "업데이트된 프로필",
        "created_at": "2025-08-16T16:34:37.617969",
        "updated_at": "2025-08-16T16:36:59.460650",
        "is_active": true
    }
}
```

### 4. 대화 (Conversations)

#### 4.1 대화 목록 조회
- **URL**: `GET /api/boxers/conversations`
- **인증**: Access Token 필요
- **Headers**: `Authorization: Bearer <access_token>`
- **Response** (200):
```json
{
    "conversations": [
        {
            "id": 1,
            "user_id": 1,
            "title": "복싱 기술 문의",
            "created_at": "2025-08-16T16:34:37.617969",
            "updated_at": "2025-08-16T16:34:37.617981",
            "is_active": true,
            "message_count": 5
        }
    ]
}
```

#### 4.2 새 대화 생성
- **URL**: `POST /api/boxers/conversations`
- **인증**: Access Token 필요
- **Headers**: `Authorization: Bearer <access_token>`
- **Request Body**:
```json
{
    "title": "string (optional, default: 'New Conversation')"
}
```
- **Response** (201):
```json
{
    "message": "Conversation created successfully",
    "conversation": {
        "id": 1,
        "user_id": 1,
        "title": "복싱 기술 문의",
        "created_at": "2025-08-16T16:34:37.617969",
        "updated_at": "2025-08-16T16:34:37.617981",
        "is_active": true,
        "message_count": 0
    }
}
```

#### 4.3 메시지 작성
- **URL**: `POST /api/boxers/conversations/{conversation_id}/messages`
- **인증**: Access Token 필요
- **Headers**: `Authorization: Bearer <access_token>`
- **Request Body**:
```json
{
    "content": "string (required)",
    "role": "string (required: 'user' or 'assistant')"
}
```
- **Response** (201):
```json
{
    "message": "Message created successfully",
    "message_data": {
        "id": 1,
        "conversation_id": 1,
        "content": "안녕하세요! 복싱 기술에 대해 질문이 있습니다.",
        "role": "user",
        "created_at": "2025-08-16T16:34:37.617969",
        "tokens_used": null
    }
}
```

### 5. 시스템

#### 5.1 헬스 체크
- **URL**: `GET /health`
- **인증**: 불필요
- **Response** (200):
```json
{
    "status": "healthy",
    "message": "Sparling API is running"
}
```

#### 5.2 루트 엔드포인트
- **URL**: `GET /`
- **인증**: 불필요
- **Response** (200):
```json
{
    "message": "Welcome to Sparling API",
    "version": "1.0.0",
    "endpoints": {
        "auth": "/api/register, /api/login, /api/refresh",
        "posts": "/api/posts",
        "boxers": "/api/boxers",
        "users": "/api/users/{id}",
        "health": "/health"
    }
}
```

---

## 📝 데이터 유효성 검증

### Weight Class 값
```javascript
const validWeightClasses = [
    'strawweight', 'flyweight', 'bantamweight', 'featherweight',
    'lightweight', 'welterweight', 'middleweight', 'light_heavyweight',
    'heavyweight', 'super_heavyweight'
];
```

### Level 값
```javascript
const validLevels = ['beginner', 'intermediate', 'advanced', 'expert'];
```

### Sex 값
```javascript
const validSexes = ['male', 'female', 'other'];
```

### Height 값
- 범위: 0-300cm
- 타입: number

---

## ⚠️ 에러 응답

### 400 Bad Request
```json
{
    "error": "Missing required fields: username and password"
}
```

### 401 Unauthorized
```json
{
    "error": "Invalid username or password"
}
```

### 403 Forbidden
```json
{
    "error": "Unauthorized to update this profile"
}
```

### 404 Not Found
```json
{
    "error": "User not found"
}
```

### 409 Conflict
```json
{
    "error": "Username already exists"
}
```

### 500 Internal Server Error
```json
{
    "error": "Failed to create user"
}
```

---

## 🔧 프론트엔드 개발 가이드

### 1. JWT 토큰 관리
```javascript
// 로그인 후 토큰 저장
const login = async (username, password) => {
    const response = await fetch('/api/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username, password })
    });
    const data = await response.json();
    
    // 토큰을 localStorage에 저장
    localStorage.setItem('access_token', data.access_token);
    localStorage.setItem('refresh_token', data.refresh_token);
    localStorage.setItem('user', JSON.stringify(data.user));
};

// API 요청 시 토큰 포함
const apiRequest = async (url, options = {}) => {
    const token = localStorage.getItem('access_token');
    return fetch(url, {
        ...options,
        headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${token}`,
            ...options.headers
        }
    });
};
```

### 2. 토큰 갱신
```javascript
const refreshToken = async () => {
    const refresh_token = localStorage.getItem('refresh_token');
    const response = await fetch('/api/refresh', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${refresh_token}`
        }
    });
    
    if (response.ok) {
        const data = await response.json();
        localStorage.setItem('access_token', data.access_token);
        return data.access_token;
    } else {
        // 리프레시 토큰도 만료된 경우 로그아웃
        logout();
        throw new Error('Token refresh failed');
    }
};
```

### 3. 에러 처리
```javascript
const handleApiError = (response) => {
    if (response.status === 401) {
        // 토큰 갱신 시도
        return refreshToken().then(() => {
            // 원래 요청 재시도
        });
    }
    
    return response.json().then(error => {
        throw new Error(error.error || 'API request failed');
    });
};
```

---

## 🚀 개발 환경 설정

### 백엔드 실행
```bash
cd sparling-api
source venv/bin/activate
python app.py
```

### 프론트엔드 실행
```bash
cd sparling-app
npm start
```

### 환경 변수
- **Backend Port**: 5001
- **Frontend Port**: 3000
- **Database**: SQLite (sparling.db)

---

## 📋 체크리스트

프론트엔드 개발 시 구현해야 할 기능들:

- [ ] 사용자 등록/로그인 폼
- [ ] JWT 토큰 관리 (저장, 갱신, 삭제)
- [ ] 게시물 목록/작성/상세보기
- [ ] 사용자 프로필 관리
- [ ] 대화 기능 (채팅)
- [ ] 필터링 기능 (weight_class, level, sex, height)
- [ ] 에러 처리 및 사용자 피드백
- [ ] 반응형 디자인
- [ ] 로딩 상태 관리
- [ ] 폼 유효성 검증

---

## 📞 지원

API 관련 문의사항이나 버그 리포트는 개발팀에 연락해주세요.

**버전**: 1.0.0  
**최종 업데이트**: 2025-08-16
