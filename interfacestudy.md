# 学习计划（Study Plan）API 接口文档

## 1. 获取学习计划列表

### 接口信息
- **方法**: `GET`
- **路径**: `/api/study-plan/all`
- **示例URL**: `http://yoru.arorms.cn/api/study-plan/all?subjectName=数学&completed=true`
- **角色要求**: 需要学生角色
- **认证**: Bearer Token
- **查询参数**:
  - `subjectName` (可选): 科目名称
  - `completed` (可选): 完成状态

### 请求示例
```
GET /api/study-plan/all?completed=true HTTP/1.1
Host: yoru.arorms.cn
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": [
    {
      "id": 2,
      "subjectName": "数学",
      "title": "九九乘法表背诵第二阶段",
      "content": "背诵九九乘法表20遍。",
      "targetCompletionTime": "2025-11-30T14:00:00",
      "reminderTime": "2025-11-29T14:00:00",
      "completed": true
    },
    {
      "id": 1,
      "subjectName": "英语",
      "title": "第一单元单词背诵",
      "content": "背诵英语书第一单元单词并默写。",
      "targetCompletionTime": "2025-11-30T17:00:00",
      "reminderTime": "2025-11-29T17:00:00",
      "completed": true
    }
  ]
}
```

## 2. 创建学习计划

### 接口信息
- **方法**: `POST`
- **路径**: `/api/study-plan`
- **示例URL**: `http://yoru.arorms.cn/api/study-plan`
- **认证**: Bearer Token
- **角色要求**: 需要学生角色
- **请求体**: JSON格式

### 请求参数
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| subjectName | string | 是 | 科目名称 |
| title | string | 是 | 计划标题 |
| content | string | 是 | 计划内容 |
| targetCompletionTime | string | 是 | 目标完成时间 (ISO 8601格式) |
| reminderTime | string | 是 | 提醒时间 (ISO 8601格式) |

### 请求示例
```json
{
  "subjectName": "化学",
  "title": "背诵元素周期表",
  "content": "背诵元素周期表10遍并默写。",
  "targetCompletionTime": "2025-12-01T23:55:00",
  "reminderTime": "2025-12-01T23:38:00"
}
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "id": 2,
    "subjectName": "数学",
    "title": "九九乘法表背诵",
    "content": "背诵九九乘法表10遍。",
    "targetCompletionTime": "2025-11-30T13:00:00",
    "reminderTime": "2025-11-29T13:00:00",
    "completed": false
  }
}
```

## 3. 更新学习计划

### 接口信息
- **方法**: `PUT`
- **路径**: `/api/study-plan/:id`
- **示例URL**: `http://yoru.arorms.cn/api/study-plan/:id`
- **认证**: Bearer Token
- **路径参数**: 
  - `id`: 学习计划ID
- **说明**: 更新学习计划（不需要提供所有参数），将字段设置为null表示不更新该字段

### 请求参数
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| subjectName | string | 否 | 科目名称 |
| title | string | 否 | 计划标题 |
| content | string | 否 | 计划内容 |
| targetCompletionTime | string | 否 | 目标完成时间 (ISO 8601格式) |
| reminderTime | string | 否 | 提醒时间 (ISO 8601格式) |

### 请求示例
```json
{
  "subjectName": "数学",
  "title": "九九乘法表背诵第二阶段",
  "content": "背诵九九乘法表20遍。",
  "targetCompletionTime": "2025-11-30T14:00:00",
  "reminderTime": "2025-11-29T14:00:00"
}
```

### 响应示例
```json
{
  "code": 1,
  "message": "Success",
  "data": {
    "id": 2,
    "subjectName": "数学",
    "title": "九九乘法表背诵第二阶段",
    "content": "背诵九九乘法表20遍。",
    "targetCompletionTime": "2025-11-30T14:00:00",
    "reminderTime": "2025-11-29T14:00:00",
    "completed": true
  }
}
```

## 4. 标记学习计划为完成

### 接口信息
- **方法**: `PUT`
- **路径**: `/api/study-plan/:id/complete`
- **示例URL**: `http://yoru.arorms.cn/api/study-plan/:id/complete`
- **认证**: Bearer Token
- **路径参数**: 
  - `id`: 学习计划ID

### 请求示例
```
PUT /api/study-plan/4/complete HTTP/1.1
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

## 5. 删除学习计划

### 接口信息
- **方法**: `DELETE`
- **路径**: `/api/study-plan/:id`
- **示例URL**: `http://yoru.arorms.cn/api/study-plan/:id`
- **认证**: Bearer Token
- **路径参数**: 
  - `id`: 学习计划ID
- **说明**: 根据ID删除学习计划（如果不是当前用户的计划则删除失败）

### 请求示例
```
DELETE /api/study-plan/3 HTTP/1.1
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
