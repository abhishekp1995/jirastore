
import sqlite3

from flask import Blueprint, request

from db.operations import create_jira, get_jira, search_jira, update_jira

jira_bp = Blueprint("jira", __name__, url_prefix="/api/jira")


@jira_bp.route("/", methods=["POST"])
def create_jira_record():
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return {"error": "Invalid or missing JSON body."}, 400

    required_fields = [
        "jira_id",
        "problem_statement",
        "system",
        "status"
    ]

    # Validate required fields
    for field in required_fields:
        if not isinstance(data.get(field), str):
            return {"error": f"{field} must be a string."}, 400

        data[field] = data[field].strip()

        if not data[field]:
            return {"error": f"{field} is required."}, 400

    # Validate optional fields
    for field in ["dev_assigned", "jira_url"]:
        value = data.get(field)

        if value is None:
            continue

        if not isinstance(value, str):
            return {"error": f"{field} must be a string."}, 400

        data[field] = value.strip() or None

    # Insert record into database
    try:
        create_jira(
            data["jira_id"],
            data["problem_statement"],
            data["system"],
            data["status"],
            data.get("dev_assigned"),
            data.get("jira_url")
        )

    except sqlite3.IntegrityError:
        return {
            "error": "JIRA ID already exists. Use Search to view or update the existing record."
        }, 409

    except sqlite3.Error:
        return {"error": "A database error occurred."}, 500

    return {"message": "JIRA record created successfully!"}, 201

@jira_bp.route("/<jira_id>", methods=["GET"])
def read_jira_record(jira_id):
    record = get_jira(jira_id)

    if record is None:
        return {"error": "JIRA record not found."}, 404

    return dict(record), 200

@jira_bp.route("/search", methods=["GET"])
def search_jira_records():
    problem_statement = request.args.get("problem_statement")
    system = request.args.get("system")
    status = request.args.get("status")
    date_from = request.args.get("date_from")
    date_to = request.args.get("date_to")

    records = search_jira(
        problem_statement=problem_statement,
        system=system,
        status=status,
        date_from=date_from,
        date_to=date_to
    )

    return {
        "count": len(records),
        "records": [dict(record) for record in records]
    }, 200

@jira_bp.route("/<jira_id>", methods=["PUT"])
def update_jira_record(jira_id):
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return {"error": "Invalid or missing JSON body."}, 400

    required_fields = [
        "problem_statement",
        "system",
        "status"
    ]

    # Validate required fields
    for field in required_fields:
        if not isinstance(data.get(field), str):
            return {"error": f"{field} must be a string."}, 400

        data[field] = data[field].strip()

        if not data[field]:
            return {"error": f"{field} is required."}, 400

    # Validate optional field
    dev_assigned = data.get("dev_assigned")

    if dev_assigned is not None:
        if not isinstance(dev_assigned, str):
            return {"error": "dev_assigned must be a string."}, 400

        dev_assigned = dev_assigned.strip() or None

    try:
        rows_updated = update_jira(
            jira_id,
            data["problem_statement"],
            data["system"],
            data["status"],
            dev_assigned
        )

    except sqlite3.Error:
        return {"error": "A database error occurred."}, 500

    if rows_updated == 0:
        return {"error": "JIRA record not found."}, 404

    return {"message": "JIRA record updated successfully!"}, 200
