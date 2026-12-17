#!/usr/bin/env bash

# Set file associations for office documents to open in Google Chrome
#
# Sets .doc, .docx, .xls, .xlsx to open with Google Chrome

if echo "$OSTYPE" | grep -qv "darwin"; then
  echo "This script is for macOS only"
  exit 1
fi

set -eux

if ! command -v duti &> /dev/null; then
  echo "Error: duti not found. Please install it with: brew install duti"
  exit 1
fi

chrome_bundle_id="com.google.Chrome"

duti -s "$chrome_bundle_id" .doc all
duti -s "$chrome_bundle_id" .docx all
duti -s "$chrome_bundle_id" .xls all
duti -s "$chrome_bundle_id" .xlsx all

echo "File associations set. .doc, .docx, .xls, and .xlsx files will now open with Google Chrome"
