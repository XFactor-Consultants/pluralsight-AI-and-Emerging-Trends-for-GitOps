cat > lambda/hello/app.py << 'EOF'
def handler(event, context):
    return { "statusCode": 200, "body": "Hello from Lambda via GitOps pipeline!" }
EOF

cat > lambda/hello/template.yaml << 'EOF'
AWSTemplateFormatVersion: '2010-09-09'
Transform: AWS::Serverless-2016-10-31
Description: Minimal Hello Lambda (SAM)

Resources:
  HelloFunction:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: gitops-course-hello
      Handler: app.handler
      Runtime: python3.11
      MemorySize: 128
      Timeout: 5
      Policies:
        - AWSLambdaBasicExecutionRole
      Events:
        Api:
          Type: Api
          Properties:
            Path: /hello
            Method: get

Outputs:
  FunctionName:
    Value: !Ref HelloFunction
  ApiUrl:
    Value: !Sub "https://${ServerlessRestApi}.execute-api.${AWS::Region}.amazonaws.com/Prod/hello"
EOF

cat > .github/workflows/deploy_lambda.yml << EOF
name: Deploy Lambda (SAM)
on:
  push:
    branches: [ "main" ]
    paths:
      - "lambda/hello/**"
      - ".github/workflows/deploy_lambda.yml"
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    env:
      AWS_REGION: $AWS_REGION
      STACK_NAME: gitops-course
    steps:
      - uses: actions/checkout@v4
      - name: Configure AWS credentials (OIDC)
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-region: \${{ env.AWS_REGION }}
          role-to-assume: $ROLE_ARN
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - name: Install AWS SAM CLI
        run: |
          pip install --upgrade pip
          pip install aws-sam-cli
      - name: Build
        working-directory: lambda/hello
        run: sam build --use-container
      - name: Deploy
        working-directory: lambda/hello
        run: |
          sam deploy \\
            --stack-name \${STACK_NAME} \\
            --resolve-s3 \\
            --capabilities CAPABILITY_IAM \\
            --no-confirm-changeset \\
            --no-fail-on-empty-changeset \\
            --region \${AWS_REGION}
EOF
