def lambda_handler(event, context):
    """A simple Lambda function to greet users."""
    name = event.get('name', 'World')
    message = f"Hello, {name}!"
    return {
        'statusCode': 200,
        'body': message
    }