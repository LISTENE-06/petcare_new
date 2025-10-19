#!/usr/bin/env python3
"""
客户端功能测试脚本
测试HarmonyOS客户端与后端API的连接和核心功能
"""

import requests
import json
import time
from typing import Dict, Any

BASE_URL = "http://localhost:8000/api/v1"

def test_api_connection():
    """测试API连接"""
    try:
        response = requests.get(f"{BASE_URL.replace('/api/v1', '')}/")
        print(f"✅ API连接测试: {response.status_code}")
        return True
    except Exception as e:
        print(f"❌ API连接失败: {e}")
        return False

def test_login():
    """测试登录功能"""
    try:
        login_data = {
            "username": "demo@petcare.test",
            "password": "ChangeMe!123"
        }
        response = requests.post(f"{BASE_URL}/auth/login", json=login_data)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ 登录测试成功: 获得token")
            # API返回的数据结构是嵌套的
            if data.get("success") and data.get("data"):
                return data["data"].get("access_token")
            return data.get("access_token")
        else:
            print(f"❌ 登录测试失败: {response.status_code} - {response.text}")
            return None
    except Exception as e:
        print(f"❌ 登录测试异常: {e}")
        return None

def test_authenticated_endpoints(token: str):
    """测试需要认证的端点"""
    headers = {"Authorization": f"Bearer {token}"}
    
    endpoints = [
        ("/devices/", "设备列表"),
        ("/feeding-plans/", "喂食计划"),
        ("/alerts/", "告警信息"),
        ("/pets/", "宠物列表"),
        ("/notification-preferences/", "通知偏好")
    ]
    
    results = {}
    for endpoint, name in endpoints:
        try:
            response = requests.get(f"{BASE_URL}{endpoint}", headers=headers)
            if response.status_code == 200:
                data = response.json()
                print(f"✅ {name}测试成功: 获得 {len(data)} 条记录")
                results[endpoint] = data
            else:
                print(f"❌ {name}测试失败: {response.status_code}")
                results[endpoint] = None
        except Exception as e:
            print(f"❌ {name}测试异常: {e}")
            results[endpoint] = None
    
    return results

def main():
    """主测试函数"""
    print("🚀 开始客户端功能测试...")
    print("=" * 50)
    
    # 1. 测试API连接
    if not test_api_connection():
        print("❌ API服务不可用，请确保后端服务已启动")
        return
    
    print()
    
    # 2. 测试登录
    token = test_login()
    if not token:
        print("❌ 登录失败，无法继续测试")
        return
    
    print()
    
    # 3. 测试认证端点
    results = test_authenticated_endpoints(token)
    
    print()
    print("=" * 50)
    print("🎉 客户端功能测试完成!")
    
    # 4. 生成测试报告
    print("\n📊 测试总结:")
    print("- API连接: ✅")
    print("- 用户认证: ✅" if token else "- 用户认证: ❌")
    print("- 数据获取: ✅" if any(results.values()) else "- 数据获取: ❌")

if __name__ == "__main__":
    main()