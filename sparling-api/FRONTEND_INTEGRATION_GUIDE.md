# Sparling Frontend Integration Guide

## 🚀 빠른 시작

### 1. 환경 설정
```bash
# 백엔드 실행
cd sparling-api
source venv/bin/activate
python app.py

# 프론트엔드 실행 (새 터미널)
cd sparling-app
npm start
```

### 2. 기본 설정
```javascript
// src/config/api.js
export const API_BASE_URL = 'http://localhost:5001/api';
export const API_ENDPOINTS = {
    REGISTER: '/register',
    LOGIN: '/login',
    REFRESH: '/refresh',
    POSTS: '/posts/',
    USERS: '/users',
    CONVERSATIONS: '/boxers/conversations',
    MESSAGES: '/boxers/conversations'
};
```

---

## 🔐 인증 시스템

### 1. 인증 컨텍스트 (React Context)
```javascript
// src/contexts/AuthContext.js
import React, { createContext, useContext, useState, useEffect } from 'react';

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
    const [user, setUser] = useState(null);
    const [accessToken, setAccessToken] = useState(null);
    const [refreshToken, setRefreshToken] = useState(null);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        // 앱 시작 시 저장된 토큰 확인
        const savedToken = localStorage.getItem('access_token');
        const savedUser = localStorage.getItem('user');
        
        if (savedToken && savedUser) {
            setAccessToken(savedToken);
            setUser(JSON.parse(savedUser));
        }
        setLoading(false);
    }, []);

    const login = async (username, password) => {
        try {
            const response = await fetch(`${API_BASE_URL}/login`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ username, password })
            });

            if (!response.ok) {
                const error = await response.json();
                throw new Error(error.error || 'Login failed');
            }

            const data = await response.json();
            
            // 토큰과 사용자 정보 저장
            localStorage.setItem('access_token', data.access_token);
            localStorage.setItem('refresh_token', data.refresh_token);
            localStorage.setItem('user', JSON.stringify(data.user));
            
            setAccessToken(data.access_token);
            setRefreshToken(data.refresh_token);
            setUser(data.user);
            
            return data;
        } catch (error) {
            throw error;
        }
    };

    const register = async (userData) => {
        try {
            const response = await fetch(`${API_BASE_URL}/register`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(userData)
            });

            if (!response.ok) {
                const error = await response.json();
                throw new Error(error.error || 'Registration failed');
            }

            return await response.json();
        } catch (error) {
            throw error;
        }
    };

    const logout = () => {
        localStorage.removeItem('access_token');
        localStorage.removeItem('refresh_token');
        localStorage.removeItem('user');
        setUser(null);
        setAccessToken(null);
        setRefreshToken(null);
    };

    const refreshAccessToken = async () => {
        try {
            const savedRefreshToken = localStorage.getItem('refresh_token');
            if (!savedRefreshToken) {
                throw new Error('No refresh token');
            }

            const response = await fetch(`${API_BASE_URL}/refresh`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Authorization': `Bearer ${savedRefreshToken}`
                }
            });

            if (!response.ok) {
                throw new Error('Token refresh failed');
            }

            const data = await response.json();
            localStorage.setItem('access_token', data.access_token);
            setAccessToken(data.access_token);
            
            return data.access_token;
        } catch (error) {
            logout();
            throw error;
        }
    };

    return (
        <AuthContext.Provider value={{
            user,
            accessToken,
            login,
            register,
            logout,
            refreshAccessToken,
            loading
        }}>
            {children}
        </AuthContext.Provider>
    );
};

export const useAuth = () => {
    const context = useContext(AuthContext);
    if (!context) {
        throw new Error('useAuth must be used within an AuthProvider');
    }
    return context;
};
```

### 2. API 클라이언트
```javascript
// src/services/api.js
import { API_BASE_URL } from '../config/api';

class ApiClient {
    constructor() {
        this.baseURL = API_BASE_URL;
    }

    async request(endpoint, options = {}) {
        const url = `${this.baseURL}${endpoint}`;
        const token = localStorage.getItem('access_token');
        
        const config = {
            headers: {
                'Content-Type': 'application/json',
                ...(token && { 'Authorization': `Bearer ${token}` }),
                ...options.headers
            },
            ...options
        };

        try {
            const response = await fetch(url, config);
            
            if (response.status === 401) {
                // 토큰 만료 시 갱신 시도
                const newToken = await this.refreshToken();
                if (newToken) {
                    config.headers['Authorization'] = `Bearer ${newToken}`;
                    return fetch(url, config);
                }
            }
            
            return response;
        } catch (error) {
            throw error;
        }
    }

    async refreshToken() {
        try {
            const refreshToken = localStorage.getItem('refresh_token');
            const response = await fetch(`${this.baseURL}/refresh`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Authorization': `Bearer ${refreshToken}`
                }
            });

            if (response.ok) {
                const data = await response.json();
                localStorage.setItem('access_token', data.access_token);
                return data.access_token;
            }
        } catch (error) {
            localStorage.removeItem('access_token');
            localStorage.removeItem('refresh_token');
            localStorage.removeItem('user');
        }
        return null;
    }

    // Posts API
    async getPosts(filters = {}) {
        const params = new URLSearchParams(filters);
        const response = await this.request(`/posts/?${params}`);
        return response.json();
    }

    async createPost(postData) {
        const response = await this.request('/posts/', {
            method: 'POST',
            body: JSON.stringify(postData)
        });
        return response.json();
    }

    // Users API
    async updateProfile(userId, profileData) {
        const response = await this.request(`/users/${userId}`, {
            method: 'PUT',
            body: JSON.stringify(profileData)
        });
        return response.json();
    }

    // Conversations API
    async getConversations() {
        const response = await this.request('/boxers/conversations');
        return response.json();
    }

    async createConversation(title = 'New Conversation') {
        const response = await this.request('/boxers/conversations', {
            method: 'POST',
            body: JSON.stringify({ title })
        });
        return response.json();
    }

    async createMessage(conversationId, content, role = 'user') {
        const response = await this.request(`/boxers/conversations/${conversationId}/messages`, {
            method: 'POST',
            body: JSON.stringify({ content, role })
        });
        return response.json();
    }
}

export const apiClient = new ApiClient();
```

---

## 📝 컴포넌트 예시

### 1. 로그인 폼
```javascript
// src/components/LoginForm.js
import React, { useState } from 'react';
import { useAuth } from '../contexts/AuthContext';

const LoginForm = () => {
    const [formData, setFormData] = useState({
        username: '',
        password: ''
    });
    const [error, setError] = useState('');
    const [loading, setLoading] = useState(false);
    const { login } = useAuth();

    const handleSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setLoading(true);

        try {
            await login(formData.username, formData.password);
            // 로그인 성공 후 리다이렉트
        } catch (error) {
            setError(error.message);
        } finally {
            setLoading(false);
        }
    };

    const handleChange = (e) => {
        setFormData({
            ...formData,
            [e.target.name]: e.target.value
        });
    };

    return (
        <form onSubmit={handleSubmit} className="login-form">
            <h2>로그인</h2>
            {error && <div className="error">{error}</div>}
            
            <div className="form-group">
                <label htmlFor="username">사용자명</label>
                <input
                    type="text"
                    id="username"
                    name="username"
                    value={formData.username}
                    onChange={handleChange}
                    required
                />
            </div>

            <div className="form-group">
                <label htmlFor="password">비밀번호</label>
                <input
                    type="password"
                    id="password"
                    name="password"
                    value={formData.password}
                    onChange={handleChange}
                    required
                />
            </div>

            <button type="submit" disabled={loading}>
                {loading ? '로그인 중...' : '로그인'}
            </button>
        </form>
    );
};

export default LoginForm;
```

### 2. 게시물 목록
```javascript
// src/components/PostList.js
import React, { useState, useEffect } from 'react';
import { apiClient } from '../services/api';

const PostList = () => {
    const [posts, setPosts] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');
    const [filters, setFilters] = useState({});

    useEffect(() => {
        fetchPosts();
    }, [filters]);

    const fetchPosts = async () => {
        try {
            setLoading(true);
            const data = await apiClient.getPosts(filters);
            setPosts(data.posts);
        } catch (error) {
            setError('게시물을 불러오는데 실패했습니다.');
        } finally {
            setLoading(false);
        }
    };

    const handleFilterChange = (key, value) => {
        setFilters(prev => ({
            ...prev,
            [key]: value
        }));
    };

    if (loading) return <div>로딩 중...</div>;
    if (error) return <div className="error">{error}</div>;

    return (
        <div className="post-list">
            <div className="filters">
                <select 
                    onChange={(e) => handleFilterChange('weight_class', e.target.value)}
                    value={filters.weight_class || ''}
                >
                    <option value="">모든 체급</option>
                    <option value="welterweight">웰터급</option>
                    <option value="middleweight">미들급</option>
                    <option value="lightweight">라이트급</option>
                </select>

                <select 
                    onChange={(e) => handleFilterChange('level', e.target.value)}
                    value={filters.level || ''}
                >
                    <option value="">모든 레벨</option>
                    <option value="beginner">초급</option>
                    <option value="intermediate">중급</option>
                    <option value="advanced">고급</option>
                    <option value="expert">전문가</option>
                </select>
            </div>

            <div className="posts">
                {posts.map(post => (
                    <div key={post.id} className="post-card">
                        <h3>{post.title}</h3>
                        <p>{post.content}</p>
                        <div className="post-meta">
                            <span>작성자: {post.user.username}</span>
                            <span>체급: {post.weight_class}</span>
                            <span>레벨: {post.level}</span>
                            <span>작성일: {new Date(post.created_at).toLocaleDateString()}</span>
                        </div>
                    </div>
                ))}
            </div>
        </div>
    );
};

export default PostList;
```

### 3. 게시물 작성 폼
```javascript
// src/components/CreatePost.js
import React, { useState } from 'react';
import { apiClient } from '../services/api';

const CreatePost = ({ onPostCreated }) => {
    const [formData, setFormData] = useState({
        title: '',
        content: '',
        weight_class: '',
        level: '',
        location_code: ''
    });
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    const handleSubmit = async (e) => {
        e.preventDefault();
        setLoading(true);
        setError('');

        try {
            const result = await apiClient.createPost(formData);
            setFormData({
                title: '',
                content: '',
                weight_class: '',
                level: '',
                location_code: ''
            });
            if (onPostCreated) {
                onPostCreated(result.post);
            }
        } catch (error) {
            setError('게시물 작성에 실패했습니다.');
        } finally {
            setLoading(false);
        }
    };

    const handleChange = (e) => {
        setFormData({
            ...formData,
            [e.target.name]: e.target.value
        });
    };

    return (
        <form onSubmit={handleSubmit} className="create-post-form">
            <h3>새 게시물 작성</h3>
            {error && <div className="error">{error}</div>}

            <div className="form-group">
                <label htmlFor="title">제목 *</label>
                <input
                    type="text"
                    id="title"
                    name="title"
                    value={formData.title}
                    onChange={handleChange}
                    required
                />
            </div>

            <div className="form-group">
                <label htmlFor="content">내용</label>
                <textarea
                    id="content"
                    name="content"
                    value={formData.content}
                    onChange={handleChange}
                    rows="4"
                />
            </div>

            <div className="form-row">
                <div className="form-group">
                    <label htmlFor="weight_class">체급</label>
                    <select
                        id="weight_class"
                        name="weight_class"
                        value={formData.weight_class}
                        onChange={handleChange}
                    >
                        <option value="">선택하세요</option>
                        <option value="strawweight">스트로급</option>
                        <option value="flyweight">플라이급</option>
                        <option value="bantamweight">밴텀급</option>
                        <option value="featherweight">페더급</option>
                        <option value="lightweight">라이트급</option>
                        <option value="welterweight">웰터급</option>
                        <option value="middleweight">미들급</option>
                        <option value="light_heavyweight">라이트헤비급</option>
                        <option value="heavyweight">헤비급</option>
                        <option value="super_heavyweight">슈퍼헤비급</option>
                    </select>
                </div>

                <div className="form-group">
                    <label htmlFor="level">레벨</label>
                    <select
                        id="level"
                        name="level"
                        value={formData.level}
                        onChange={handleChange}
                    >
                        <option value="">선택하세요</option>
                        <option value="beginner">초급</option>
                        <option value="intermediate">중급</option>
                        <option value="advanced">고급</option>
                        <option value="expert">전문가</option>
                    </select>
                </div>
            </div>

            <div className="form-group">
                <label htmlFor="location_code">지역</label>
                <input
                    type="text"
                    id="location_code"
                    name="location_code"
                    value={formData.location_code}
                    onChange={handleChange}
                    placeholder="예: SEOUL, BUSAN"
                />
            </div>

            <button type="submit" disabled={loading}>
                {loading ? '작성 중...' : '게시물 작성'}
            </button>
        </form>
    );
};

export default CreatePost;
```

---

## 🎨 스타일링 가이드

### 1. 기본 CSS 변수
```css
/* src/styles/variables.css */
:root {
    /* Colors */
    --primary-color: #e74c3c;
    --secondary-color: #2c3e50;
    --accent-color: #f39c12;
    --success-color: #27ae60;
    --error-color: #e74c3c;
    --warning-color: #f39c12;
    
    /* Background colors */
    --bg-primary: #ffffff;
    --bg-secondary: #f8f9fa;
    --bg-dark: #2c3e50;
    
    /* Text colors */
    --text-primary: #2c3e50;
    --text-secondary: #7f8c8d;
    --text-light: #ffffff;
    
    /* Spacing */
    --spacing-xs: 0.25rem;
    --spacing-sm: 0.5rem;
    --spacing-md: 1rem;
    --spacing-lg: 1.5rem;
    --spacing-xl: 2rem;
    
    /* Border radius */
    --border-radius-sm: 4px;
    --border-radius-md: 8px;
    --border-radius-lg: 12px;
    
    /* Shadows */
    --shadow-sm: 0 1px 3px rgba(0,0,0,0.12);
    --shadow-md: 0 4px 6px rgba(0,0,0,0.1);
    --shadow-lg: 0 10px 15px rgba(0,0,0,0.1);
}
```

### 2. 폼 스타일
```css
/* src/styles/forms.css */
.form-group {
    margin-bottom: var(--spacing-md);
}

.form-group label {
    display: block;
    margin-bottom: var(--spacing-xs);
    font-weight: 600;
    color: var(--text-primary);
}

.form-group input,
.form-group select,
.form-group textarea {
    width: 100%;
    padding: var(--spacing-sm);
    border: 1px solid #ddd;
    border-radius: var(--border-radius-sm);
    font-size: 1rem;
    transition: border-color 0.2s ease;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
    outline: none;
    border-color: var(--primary-color);
    box-shadow: 0 0 0 2px rgba(231, 76, 60, 0.2);
}

.form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: var(--spacing-md);
}

button {
    background-color: var(--primary-color);
    color: var(--text-light);
    border: none;
    padding: var(--spacing-sm) var(--spacing-lg);
    border-radius: var(--border-radius-sm);
    font-size: 1rem;
    font-weight: 600;
    cursor: pointer;
    transition: background-color 0.2s ease;
}

button:hover:not(:disabled) {
    background-color: #c0392b;
}

button:disabled {
    background-color: var(--text-secondary);
    cursor: not-allowed;
}

.error {
    color: var(--error-color);
    background-color: rgba(231, 76, 60, 0.1);
    padding: var(--spacing-sm);
    border-radius: var(--border-radius-sm);
    margin-bottom: var(--spacing-md);
}
```

---

## 🔧 유틸리티 함수

### 1. 날짜 포맷팅
```javascript
// src/utils/dateUtils.js
export const formatDate = (dateString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('ko-KR', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    });
};

export const formatRelativeTime = (dateString) => {
    const date = new Date(dateString);
    const now = new Date();
    const diffInSeconds = Math.floor((now - date) / 1000);

    if (diffInSeconds < 60) return '방금 전';
    if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}분 전`;
    if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}시간 전`;
    if (diffInSeconds < 2592000) return `${Math.floor(diffInSeconds / 86400)}일 전`;
    
    return formatDate(dateString);
};
```

### 2. 유효성 검증
```javascript
// src/utils/validation.js
export const validateUsername = (username) => {
    if (username.length < 3) return '사용자명은 3자 이상이어야 합니다.';
    if (username.length > 80) return '사용자명은 80자 이하여야 합니다.';
    return null;
};

export const validatePassword = (password) => {
    if (password.length < 6) return '비밀번호는 6자 이상이어야 합니다.';
    return null;
};

export const validateHeight = (height) => {
    if (height && (height <= 0 || height > 300)) {
        return '키는 0-300cm 사이여야 합니다.';
    }
    return null;
};

export const validateForm = (formData, rules) => {
    const errors = {};
    
    Object.keys(rules).forEach(field => {
        const value = formData[field];
        const rule = rules[field];
        
        if (rule.required && !value) {
            errors[field] = `${field}는 필수 항목입니다.`;
        } else if (value && rule.validator) {
            const error = rule.validator(value);
            if (error) errors[field] = error;
        }
    });
    
    return errors;
};
```

---

## 📱 반응형 디자인

### 1. 미디어 쿼리
```css
/* src/styles/responsive.css */
/* Mobile First Approach */

/* Small devices (phones, 576px and down) */
@media (max-width: 575.98px) {
    .container {
        padding: 0 var(--spacing-sm);
    }
    
    .form-row {
        grid-template-columns: 1fr;
    }
    
    .post-card {
        margin-bottom: var(--spacing-md);
    }
}

/* Medium devices (tablets, 768px and down) */
@media (max-width: 767.98px) {
    .filters {
        flex-direction: column;
        gap: var(--spacing-sm);
    }
}

/* Large devices (desktops, 992px and down) */
@media (max-width: 991.98px) {
    .sidebar {
        display: none;
    }
}

/* Extra large devices (large desktops, 1200px and down) */
@media (max-width: 1199.98px) {
    .container {
        max-width: 960px;
    }
}
```

---

## 🚀 배포 준비

### 1. 환경 변수 설정
```javascript
// src/config/config.js
const config = {
    development: {
        API_BASE_URL: 'http://localhost:5001/api',
        DEBUG: true
    },
    production: {
        API_BASE_URL: 'https://your-api-domain.com/api',
        DEBUG: false
    }
};

export default config[process.env.NODE_ENV || 'development'];
```

### 2. 빌드 스크립트
```json
// package.json
{
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject"
  }
}
```

---

## 📋 체크리스트

### 개발 완료 체크리스트
- [ ] 인증 시스템 구현 (로그인/회원가입)
- [ ] JWT 토큰 관리 및 자동 갱신
- [ ] 게시물 CRUD 기능
- [ ] 사용자 프로필 관리
- [ ] 대화/채팅 기능
- [ ] 필터링 및 검색 기능
- [ ] 반응형 디자인 적용
- [ ] 에러 처리 및 사용자 피드백
- [ ] 로딩 상태 관리
- [ ] 폼 유효성 검증
- [ ] 접근성 (a11y) 고려
- [ ] 성능 최적화
- [ ] 테스트 코드 작성
- [ ] 문서화 완료

### 배포 전 체크리스트
- [ ] 환경 변수 설정
- [ ] API 엔드포인트 URL 확인
- [ ] CORS 설정 확인
- [ ] 빌드 테스트
- [ ] 성능 테스트
- [ ] 보안 검토
- [ ] 사용자 테스트

---

이 가이드를 따라하면 Sparling 앱의 프론트엔드를 효율적으로 개발할 수 있습니다! 🚀
