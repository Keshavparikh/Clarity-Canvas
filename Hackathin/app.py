from flask import Flask, render_template, jsonify, request
import os

# Initialize Flask app, pointing template and static folders to 'Google Stitch'
app = Flask(__name__, template_folder='Google Stitch', static_folder='Google Stitch')

@app.route('/')
def home():
    # Render the blank canvas by default, or an index if preferred
    return render_template('home_blank_canvascode.html')

@app.route('/active')
def active():
    return render_template('active_draftingcode.html')

@app.route('/archive')
def archive():
    return render_template('archivecode.html')

@app.route('/processing')
def processing():
    return render_template('processing_statecode.html')

@app.route('/review')
def review():
    return render_template('review_marginaliacode.html')

# API Endpoints for future frontend integration
@app.route('/api/analyze', methods=['POST'])
def analyze_text():
    """
    Dummy endpoint for AI analysis.
    The frontend can POST the document text here.
    """
    data = request.get_json()
    if not data or 'text' not in data:
        return jsonify({"error": "No text provided"}), 400
    
    text = data['text']
    # Example AI logic would go here
    insights = [
        {"type": "suggestion", "content": "Consider making this more concise."},
        {"type": "insight", "content": "The tone is very professional."}
    ]
    #comment
    return jsonify({"insights": insights, "status": "success"})

@app.route('/api/save', methods=['POST'])
def save_document():
    """
    Dummy endpoint for saving the document.
    """
    data = request.get_json()
    # Save logic would go here
    return jsonify({"status": "saved", "id": "doc_123"})

if __name__ == '__main__':
    # Run the Flask app on port 5000
    app.run(debug=True, host='0.0.0.0', port=5000)
