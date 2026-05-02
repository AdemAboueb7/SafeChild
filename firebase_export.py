#!/usr/bin/env python3
"""
Export Firebase data in a structured way.

Supports:
- Realtime Database -> single JSON file
- Firestore -> one JSON file per collection (including subcollections)

Usage examples:
  python firebase_export.py --service-account path/to/serviceAccount.json \
      --database-type realtime \
      --database-url https://your-project-id-default-rtdb.firebaseio.com \
      --output-dir exports

  python firebase_export.py --service-account path/to/serviceAccount.json \
      --database-type firestore \
      --project-id your-project-id \
      --output-dir exports
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List

import firebase_admin
from firebase_admin import credentials, db, firestore


def iso_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def ensure_dir(path: Path) -> None:
    path.mkdir(parents=True, exist_ok=True)


def init_firebase(service_account: str, database_type: str, database_url: str | None) -> None:
    cred = credentials.Certificate(service_account)

    if database_type == "realtime":
        if not database_url:
            raise ValueError("--database-url is required for realtime database export.")
        firebase_admin.initialize_app(cred, {"databaseURL": database_url})
    else:
        firebase_admin.initialize_app(cred)


def export_realtime_database(output_dir: Path) -> Path:
    ref = db.reference("/")
    data = ref.get()

    export_payload = {
        "metadata": {
            "source": "firebase_realtime_database",
            "exported_at_utc": iso_now(),
        },
        "data": data,
    }

    output_file = output_dir / "realtime_export.json"
    with output_file.open("w", encoding="utf-8") as f:
        json.dump(export_payload, f, ensure_ascii=False, indent=2)

    return output_file


def sanitize_path(value: str) -> str:
    return value.replace("/", "__")


def convert_firestore_value(value: Any) -> Any:
    if isinstance(value, datetime):
        return value.astimezone(timezone.utc).isoformat()
    if isinstance(value, list):
        return [convert_firestore_value(item) for item in value]
    if isinstance(value, dict):
        return {k: convert_firestore_value(v) for k, v in value.items()}
    return value


def walk_document_subcollections(doc_ref: firestore.DocumentReference) -> Dict[str, Any]:
    subcollections_data: Dict[str, List[Dict[str, Any]]] = {}

    for subcol_ref in doc_ref.collections():
        docs_list: List[Dict[str, Any]] = []
        for subdoc in subcol_ref.stream():
            subdoc_data = subdoc.to_dict() or {}
            docs_list.append(
                {
                    "id": subdoc.id,
                    "path": subdoc.reference.path,
                    "fields": convert_firestore_value(subdoc_data),
                    "subcollections": walk_document_subcollections(subdoc.reference),
                }
            )
        subcollections_data[subcol_ref.id] = docs_list

    return subcollections_data


def export_firestore(output_dir: Path, project_id: str | None) -> List[Path]:
    client = firestore.client()
    written_files: List[Path] = []

    root_manifest: Dict[str, Any] = {
        "metadata": {
            "source": "cloud_firestore",
            "project_id": project_id,
            "exported_at_utc": iso_now(),
        },
        "collections": [],
    }

    for collection_ref in client.collections():
        collection_docs: List[Dict[str, Any]] = []
        for doc in collection_ref.stream():
            doc_data = doc.to_dict() or {}
            collection_docs.append(
                {
                    "id": doc.id,
                    "path": doc.reference.path,
                    "fields": convert_firestore_value(doc_data),
                    "subcollections": walk_document_subcollections(doc.reference),
                }
            )

        collection_payload = {
            "metadata": {
                "source": "cloud_firestore",
                "collection": collection_ref.id,
                "exported_at_utc": iso_now(),
            },
            "documents": collection_docs,
        }

        filename = f"firestore_{sanitize_path(collection_ref.id)}.json"
        output_file = output_dir / filename
        with output_file.open("w", encoding="utf-8") as f:
            json.dump(collection_payload, f, ensure_ascii=False, indent=2)

        written_files.append(output_file)
        root_manifest["collections"].append(
            {
                "collection": collection_ref.id,
                "documents_count": len(collection_docs),
                "file": filename,
            }
        )

    manifest_file = output_dir / "firestore_manifest.json"
    with manifest_file.open("w", encoding="utf-8") as f:
        json.dump(root_manifest, f, ensure_ascii=False, indent=2)
    written_files.append(manifest_file)

    return written_files


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Export Firebase data to structured JSON.")
    parser.add_argument(
        "--service-account",
        required=True,
        help="Path to Firebase service account JSON key file.",
    )
    parser.add_argument(
        "--database-type",
        required=True,
        choices=["realtime", "firestore"],
        help="Firebase database type to export.",
    )
    parser.add_argument(
        "--database-url",
        help="Realtime Database URL (required for --database-type realtime).",
    )
    parser.add_argument(
        "--project-id",
        help="Firestore project ID (optional if implied by service account).",
    )
    parser.add_argument(
        "--output-dir",
        default="firebase_exports",
        help="Directory where export files will be written.",
    )
    return parser


def main() -> None:
    parser = build_arg_parser()
    args = parser.parse_args()

    output_dir = Path(args.output_dir)
    ensure_dir(output_dir)

    init_firebase(
        service_account=args.service_account,
        database_type=args.database_type,
        database_url=args.database_url,
    )

    if args.database_type == "realtime":
        output_file = export_realtime_database(output_dir)
        print(f"[OK] Realtime Database exported to: {output_file}")
        return

    files = export_firestore(output_dir, args.project_id)
    print("[OK] Firestore export complete. Files:")
    for file_path in files:
        print(f" - {file_path}")


if __name__ == "__main__":
    main()
