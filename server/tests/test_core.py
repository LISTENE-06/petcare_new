import json


def _auth_header(token: str):
    return {'Authorization': f'Bearer {token}'}


def test_end_to_end(client):
    register_payload = {
        'email': 'test@example.com',
        'password': 'StrongPass123!',
        'full_name': 'Test User'
    }
    response = client.post('/api/v1/auth/register', json=register_payload)
    assert response.status_code == 201

    login_payload = {
        'username': 'test@example.com',
        'password': 'StrongPass123!'
    }
    response = client.post('/api/v1/auth/login', json=login_payload)
    assert response.status_code == 200
    data = response.json()['data']
    access_token = data['access_token']

    pet_payload = {
        'name': 'Coco',
        'species': 'cat'
    }
    response = client.post('/api/v1/pets/', json=pet_payload, headers=_auth_header(access_token))
    assert response.status_code == 200
    pet_id = response.json()['data']['id']

    device_payload = {
        'sn': 'SN-TEST-123',
        'name': 'Living Room Feeder'
    }
    response = client.post('/api/v1/devices/bind', json=device_payload, headers=_auth_header(access_token))
    assert response.status_code == 201
    device_id = response.json()['data']['id']

    plan_payload = {
        'pet_id': pet_id,
        'device_id': device_id,
        'plan_name': 'Morning Plan',
        'grams': 40,
        'feed_type': 'dry_food',
        'enabled': True,
        'slots': [
            {'weekday': 0, 'time': '08:00', 'grams': 40}
        ]
    }
    response = client.post('/api/v1/feeding-plans/', json=plan_payload, headers=_auth_header(access_token))
    assert response.status_code == 201
    plan_id = response.json()['data']['id']

    response = client.post(f'/api/v1/feeding-plans/{plan_id}/simulate', headers=_auth_header(access_token))
    assert response.status_code == 200

    feed_response = client.post(f'/api/v1/devices/{device_id}/commands/feed', json={'grams': 20}, headers=_auth_header(access_token))
    assert feed_response.status_code == 200

    metric_payload = {
        'device_id': device_id,
        'pet_id': pet_id,
        'metric': 'weight',
        'value': 4.6
    }
    ingest_response = client.post('/api/v1/metrics/ingest', json=metric_payload, headers=_auth_header(access_token))
    assert ingest_response.status_code == 200

    metrics_response = client.get(f'/api/v1/metrics/pets/{pet_id}', headers=_auth_header(access_token), params={'metric': 'weight'})
    assert metrics_response.status_code == 200
    assert len(metrics_response.json()['data']) >= 1

    alerts_response = client.get('/api/v1/alerts/', headers=_auth_header(access_token))
    assert alerts_response.status_code == 200
