#!/usr/bin/env python3
"""Fetch abstracts from Semantic Scholar API and update bib files."""

import html
import json
import re
import sys
import time
import urllib.request
from pathlib import Path


def parse_bib_entries(bib_content):
    """Parse bib file and return list of (key, entry_text, doi, has_abstract) tuples."""
    entries = []
    # Match @type{key, ... }
    pattern = r'(?m)^\s*(@\w+\{[^,]+,.*?)(?=\n[ \t]*@|\Z)'
    matches = re.findall(pattern, bib_content, re.DOTALL)
    for match in matches:
        key_match = re.match(r'@\w+\{([^,]+),', match)
        if key_match:
            key = key_match.group(1).strip()
            doi_match = re.search(r'(?i)\bdoi\s*=\s*[{"]([^}"]+)[}"]', match)
            doi = doi_match.group(1).strip() if doi_match else None
            has_abstract = bool(re.search(r'(?i)\babstract\s*=', match))
            entries.append((key, match, doi, has_abstract))
    return entries


def clean_abstract(text):
    """Clean LaTeX/HTML markup from abstract text."""
    if not text:
        return None
    # Never silently delete equations or values represented only as graphics.
    text = html.unescape(text)
    if re.search(r'<(?:inline-formula|inline-graphic|mml:|math|tex-math|alternatives|sup|sub|img)|\(\s*\)', text, re.I):
        print("  Formula or missing value detected. Please enter the abstract manually.")
        return None
    text = re.sub(r'</?(?:p|b|strong|i|em|br)\s*/?>', '', text, flags=re.I)
    if re.search(r'<[a-zA-Z/][^>]*>', text):
        return None
    return re.sub(r'\s+', ' ', text).strip()


def fetch_abstract(doi):
    """Fetch abstract from Semantic Scholar API."""
    url = f"https://api.semanticscholar.org/graph/v1/paper/DOI:{doi}?fields=abstract"
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode())
            abstract = data.get('abstract', '')
            return clean_abstract(abstract)
    except Exception as e:
        print(f"  Error fetching {doi}: {e}")
        return None


def add_abstract(entry_text, abstract):
    """Insert one missing field, preserving entry separators and unrelated bytes."""
    trimmed = entry_text.rstrip()
    if not trimmed.endswith("}"):
        raise ValueError("Cannot locate end of BibTeX entry")
    body = trimmed[:-1].rstrip()
    if not body.endswith(","):
        body += ","
    escaped = abstract.replace('{', r'\{').replace('}', r'\}')
    return body + f'\n  abstract    = {{{escaped}}}\n}}' + entry_text[len(trimmed):]


def update_bib_file(filepath):
    path = Path(filepath)
    content = path.read_text(encoding="utf-8")
    updated = 0
    for key, entry_text, doi, has_abstract in parse_bib_entries(content):
        if has_abstract or not doi:
            continue
        print(f"  [{key}] Fetching abstract for DOI:{doi}...")
        abstract = fetch_abstract(doi)
        time.sleep(1)
        if abstract:
            content = content.replace(entry_text, add_abstract(entry_text, abstract), 1)
            updated += 1
    if updated:
        path.write_text(content, encoding="utf-8")
    print(f"Updated {updated} entries in {filepath}")
    return updated


if __name__ == '__main__':
    if len(sys.argv) > 1:
        sys.exit("Only missing abstracts are fetched. Remove an existing field explicitly to refresh it.")
    update_bib_file('_bibliography/papers.bib')
