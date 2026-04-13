import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    """
    Lambda function handler for the Greeting API
    
    Args:
        event: API Gateway event
        context: Lambda context object
    
    Returns:
        HTTP response with greeting message
    """
    logger.info(f"Received event: {json.dumps(event)}")
    
    try:
        # Extract name from query parameters or path parameters
        name = event.get('queryStringParameters', {}).get('name') if event.get('queryStringParameters') else None
        name = name or event.get('pathParameters', {}).get('name') if event.get('pathParameters') else None
        name = name or 'World'
        
        # Create response
        message = f"Hello, {name}!"
        
        response = {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps({
                'message': message,
                'timestamp': context.invoked_function_arn
            })
        }
        
        logger.info(f"Response: {json.dumps(response)}")
        return response
        
    except Exception as e:
        logger.error(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps({
                'error': 'Internal Server Error',
                'message': str(e)
            })
        }