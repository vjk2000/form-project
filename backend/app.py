from flask import Flask, request, jsonify
from flask_migrate import Migrate
from flask_cors import CORS
from config import Config
from models import db, Contact

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    CORS(app)  # allow all origins by default; in production restrict this

    db.init_app(app)
    migrate = Migrate(app, db)

    @app.route("/api/submit", methods=["POST"])
    def submit():
        data = request.get_json() or {}
        # Basic server-side validation
        name = data.get("name", "").strip()
        email = data.get("email", "").strip()
        phone = data.get("phone", "").strip()
        message = data.get("message", "").strip()

        if not name or not email:
            return jsonify({"error": "name and email are required"}), 400

        # Could add more validation: proper email regex, sanitization, rate limit, captcha etc.
        try:
            contact = Contact(name=name, email=email, phone=phone, message=message)
            db.session.add(contact)
            db.session.commit()
        except Exception as e:
            db.session.rollback()
            # log exception in real app
            return jsonify({"error": "database error"}), 500

        return jsonify({"message": "Form saved"}), 201

    # optional health check
    @app.route("/health")
    def health():
        return jsonify({"status": "ok"})

    return app

# for flask CLI or running directly
if __name__ == "__main__":
    app = create_app()
    app.run(host="0.0.0.0", port=5000, debug=True)
