from flask import Flask, request, jsonify
from kafka import KafkaProducer, KafkaConsumer
import ollama
import json
import threading
import time
import logging
from datetime import datetime
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Kafka configuration
KAFKA_BROKER = os.getenv('KAFKA_BROKER', 'localhost:9092')
GROUP_ID = 'llm-agent-group'

# Ollama configuration
OLLAMA_HOST = os.getenv('OLLAMA_HOST', 'http://localhost:11434')
OLLAMA_MODEL = os.getenv('OLLAMA_MODEL', 'llama2')

# Initialize Kafka producer
producer = KafkaProducer(
    bootstrap_servers=[KAFKA_BROKER],
    value_serializer=lambda v: json.dumps(v).encode('utf-8'),
    key_serializer=lambda k: k.encode('utf-8') if k else None
)

class LLMAgent:
    def __init__(self):
        self.model = OLLAMA_MODEL
        self.ollama_host = OLLAMA_HOST
        # Configure Ollama client
        ollama.configure(host=self.ollama_host)
        self.consumer_thread = None
        self.running = False

    def start_consuming(self):
        """Start consuming messages from Kafka"""
        self.running = True
        self.consumer_thread = threading.Thread(target=self._consume_messages)
        self.consumer_thread.daemon = True
        self.consumer_thread.start()
        logger.info("LLM Agent started consuming messages")

    def stop_consuming(self):
        """Stop consuming messages"""
        self.running = False
        if self.consumer_thread:
            self.consumer_thread.join()
        logger.info("LLM Agent stopped consuming messages")

    def _consume_messages(self):
        """Consume messages from Kafka topic"""
        consumer = KafkaConsumer(
            'task.llm-agent.request',
            bootstrap_servers=[KAFKA_BROKER],
            group_id=GROUP_ID,
            value_deserializer=lambda x: json.loads(x.decode('utf-8')),
            auto_offset_reset='earliest',
            enable_auto_commit=True
        )

        logger.info("LLM Agent listening for tasks...")

        try:
            for message in consumer:
                if not self.running:
                    break

                task = message.value
                logger.info(f"Received task: {task['id']}")

                # Process the task
                result = self.process_task(task)

                # Send response back
                response_topic = 'task.llm-agent.response'
                producer.send(response_topic, key=task['id'], value=result)
                producer.flush()

                logger.info(f"Sent response for task: {task['id']}")

        except Exception as e:
            logger.error(f"Error consuming messages: {e}")
        finally:
            consumer.close()

    def process_task(self, task):
        """Process a task using Ollama LLM"""
        try:
            task_id = task['id']
            description = task['description']

            logger.info(f"Processing task {task_id}: {description}")

            # Create a reasoning prompt based on task description
            prompt = self._create_reasoning_prompt(description)

            # Call Ollama for reasoning
            response = ollama.chat(
                model=self.model,
                messages=[{'role': 'user', 'content': prompt}],
                options={
                    'temperature': 0.7,
                    'top_p': 0.9,
                    'num_predict': 500
                }
            )

            result = response['message']['content']

            # Create response
            task_result = {
                'taskId': task_id,
                'agent': 'llm-agent',
                'result': result,
                'timestamp': datetime.now().isoformat(),
                'status': 'completed'
            }

            return task_result

        except Exception as e:
            logger.error(f"Error processing task {task['id']}: {e}")
            return {
                'taskId': task['id'],
                'agent': 'llm-agent',
                'result': f"Error: {str(e)}",
                'timestamp': datetime.now().isoformat(),
                'status': 'failed'
            }

    def _create_reasoning_prompt(self, description):
        """Create a reasoning prompt based on task description"""
        base_prompt = f"""You are an AI reasoning agent in a multi-agent system. Your task is: {description}

Please provide a detailed analysis and reasoning for this task. Consider:
1. What is being asked
2. What information or steps are needed
3. Any potential challenges or considerations
4. A clear plan or approach to solve this

Provide your response in a structured format with clear reasoning."""

        # Customize prompt based on task type
        if 'analyse' in description.lower() or 'analysis' in description.lower():
            base_prompt += "\n\nFocus on analytical reasoning and identifying key insights."
        elif 'plan' in description.lower():
            base_prompt += "\n\nFocus on creating a step-by-step plan with clear objectives."
        elif 'summarize' in description.lower():
            base_prompt += "\n\nFocus on extracting key points and providing a concise summary."

        return base_prompt

# Initialize the LLM Agent
llm_agent = LLMAgent()

@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'python-llm-agent',
        'timestamp': datetime.now().isoformat(),
        'ollama_model': OLLAMA_MODEL
    })

@app.route('/test-ollama', methods=['GET'])
def test_ollama():
    """Test Ollama connection"""
    try:
        # Simple test prompt
        response = ollama.chat(
            model=OLLAMA_MODEL,
            messages=[{'role': 'user', 'content': 'Hello, respond with just "Ollama is working"'}]
        )

        return jsonify({
            'status': 'success',
            'ollama_response': response['message']['content'],
            'model': OLLAMA_MODEL
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'error': str(e),
            'model': OLLAMA_MODEL
        }), 500

@app.route('/models', methods=['GET'])
def list_models():
    """List available Ollama models"""
    try:
        models = ollama.list()
        return jsonify({
            'models': [model['name'] for model in models['models']],
            'current_model': OLLAMA_MODEL
        })
    except Exception as e:
        return jsonify({
            'error': str(e)
        }), 500

if __name__ == '__main__':
    # Start the Kafka consumer in a separate thread
    llm_agent.start_consuming()

    # Start Flask app
    logger.info("Starting LLM Agent Flask application...")
    app.run(host='0.0.0.0', port=5001, debug=False)

    # Cleanup on exit
    llm_agent.stop_consuming()