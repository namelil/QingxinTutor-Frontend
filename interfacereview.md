# 评价系统（Review）API 接口文档

## 1. 获取用户的所有评价

### 接口信息
- **方法**: `GET`
- **路径**: `/api/review/all`
- **示例URL**: `http://yoru.arorms.cn/api/review/all`
- **描述**: 获取当前用户的所有评价
- **认证**: Bearer Token（需要授权）

### 请求示例
```
GET /api/review/all HTTP/1.1
Host: yoru.arorms.cn
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": [
    {
      "id": 3,
      "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
      "username": "Yoru",
      "teacherId": 1,
      "teacherName": "张伟",
      "rating": 4,
      "title": "Maybe good",
      "content": "Good!",
      "createTime": "2025-11-25T18:38:42"
    },
    {
      "id": 1,
      "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
      "username": "Yoru",
      "teacherId": 2,
      "teacherName": "李娜",
      "rating": 5,
      "title": "Good teacher",
      "content": "The best teacher I have encountered.",
      "createTime": "2025-11-25T18:36:50"
    },
    {
      "id": 4,
      "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
      "username": "Yoru",
      "teacherId": 4,
      "teacherName": "陈芳",
      "rating": 2,
      "title": "Bad",
      "content": "Bad!",
      "createTime": "2025-11-25T18:38:42"
    },
    {
      "id": 8,
      "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
      "username": "Yoru",
      "teacherId": 5,
      "teacherName": "王宏",
      "rating": 3,
      "title": "Gooooooooood teacher",
      "content": "GOOOOOD!",
      "createTime": "2025-11-28T21:58:30"
    }
  ]
}
```

## 2. 根据ID获取评价详情

### 接口信息
- **方法**: `GET`
- **路径**: `/api/review/:id`
- **示例URL**: `http://yoru.arorms.cn/api/review/:id`
- **认证**: Bearer Token（需要授权）
- **路径参数**: 
  - `id`: 评价ID

### 请求示例
```
GET /api/review/1 HTTP/1.1
Host: yoru.arorms.cn
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "id": 1,
    "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
    "username": "Yoru",
    "teacherId": 2,
    "teacherName": "李娜",
    "rating": 5,
    "title": "Good teacher",
    "content": "The best teacher I have encountered.",
    "createTime": "2025-11-25T18:36:50"
  }
}
```

## 3. 创建新评价

### 接口信息
- **方法**: `POST`
- **路径**: `/api/review`
- **示例URL**: `http://yoru.arorms.cn/api/review`
- **认证**: Bearer Token（需要授权）
- **角色要求**: 需要学生角色
- **请求体**: JSON格式

### 请求参数
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| teacherId | number | 是 | 教师ID |
| rating | number | 是 | 评分（1-5） |
| title | string | 是 | 评价标题 |
| content | string | 是 | 评价内容 |

### 请求示例
```json
{
  "teacherId": 5,
  "rating": 4,
  "title": "Gooood teacher",
  "content": "GOOOOOOOD!"
}
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "id": 8,
    "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
    "username": "Yoru",
    "teacherId": 5,
    "teacherName": "王宏",
    "rating": 4,
    "title": "Gooood teacher",
    "content": "GOOOOOOOD!",
    "createTime": "2025-11-28T21:58:30.174882"
  }
}
```

## 4. 更新评价

### 接口信息
- **方法**: `PUT`
- **路径**: `/api/review/:id`
- **示例URL**: `http://yoru.arorms.cn/api/review/:id`
- **认证**: Bearer Token（需要授权）
- **角色要求**: 需要学生角色
- **路径参数**: 
  - `id`: 评价ID
- **说明**: 更新评价（不需要提供所有参数），将字段设置为null表示不更新该字段

### 请求参数
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| rating | number | 否 | 评分（1-5） |
| title | string | 否 | 评价标题 |
| content | string | 否 | 评价内容 |

### 请求示例
```json
{
  "rating": 3,
  "title": "Gooooooooood teacher",
  "content": "GOOOOOD!"
}
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "id": 8,
    "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb1",
    "username": "Yoru",
    "teacherId": 5,
    "teacherName": "王宏",
    "rating": 3,
    "title": "Gooooooooood teacher",
    "content": "GOOOOOD!",
    "createTime": "2025-11-28T21:58:30"
  }
}
```

## 5. 删除评价

### 接口信息
- **方法**: `DELETE`
- **路径**: `/api/review/:id`
- **示例URL**: `http://yoru.arorms.cn/api/review/:id`
- **认证**: Bearer Token（需要授权）
- **角色要求**: 需要学生角色
- **说明**: 根据ID删除评价（如果不是当前用户的评价则删除失败）
- **路径参数**: 
  - `id`: 评价ID

### 请求示例
```
DELETE /api/review/8 HTTP/1.1
Host: yoru.arorms.cn
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": null
}
```

## 6. 获取教师的评价列表

### 接口信息
- **方法**: `GET`
- **路径**: `/api/review/teacher/:teacherId`
- **示例URL**: `http://yoru.arorms.cn/api/review/teacher/:teacherId?pageNum=1&pageSize=1`
- **认证**: Bearer Token（需要授权）
- **路径参数**: 
  - `teacherId`: 教师ID
- **查询参数**: 
  - `pageNum`: 页码（默认为1）
  - `pageSize`: 每页数量（默认为10）
- **说明**: 获取指定教师的评价列表

### 请求示例
```
GET /api/review/teacher/2?pageNum=1&pageSize=1 HTTP/1.1
Host: yoru.arorms.cn
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "total": 2,
    "list": [
      {
        "id": 2,
        "userId": "36418c97-ab09-4f8a-8a0c-52c549c42fb2",
        "username": "Yoru",
        "teacherId": 2,
        "rating": 4,
        "title": "Nice teacher",
        "content": "Nice.",
        "createTime": "2025-11-25T18:38:42"
      }
    ],
    "pageNum": 1,
    "pageSize": 1,
    "size": 1,
    "startRow": 1,
    "endRow": 1,
    "pages": 2,
    "prePage": 0,
    "nextPage": 2,
    "isFirstPage": true,
    "isLastPage": false,
    "hasPreviousPage": false,
    "hasNextPage": true,
    "navigatePages": 8,
    "navigatepageNums": [
      1,
      2
    ],
    "navigateFirstPage": 1,
    "navigateLastPage": 2
  }
}
```
