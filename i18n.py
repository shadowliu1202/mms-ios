import configparser
import io
import json
import os
import pandas as pd
import re
import requests
from pandas import ExcelFile, Series


def load_excel(url: str) -> ExcelFile:
    response = requests.get(url)
    bytes_file_obj = io.BytesIO()
    bytes_file_obj.write(response.content)
    bytes_file_obj.seek(0)
    return pd.ExcelFile(bytes_file_obj, engine="openpyxl")


def is_ignored_sheet(name: str, ignored_tags: list) -> bool:
    for tag in ignored_tags:
        if tag in str(name):
            return True
    return False


def get_key(sheet_name: str, row: Series) -> str:
    return "{}_{}".format(sheet_name, row["Key"]).lower()


def get_value(lang: str, row: Series) -> str:
    cell_value = row.get(lang, "")
    value = "" if pd.isna(cell_value) else str(cell_value)
    value = re.sub(r"\{[\w\.]*\}", "%@", value)
    value = re.sub(r"%\.[0-9]+f", "%@", value)
    value = value.replace("%s", "%@").replace("%d", "%@")
    value = value.replace("\"", "\\\"")
    return value


config = configparser.ConfigParser()
config.read('config.ini')

URL_TEMPLATE = "https://docs.google.com/spreadsheet/ccc?key={}&output=xlsx"

SHEET_ID = config["DEFAULT"]["sheet_id"]
languages = config["DEFAULT"]["culture_codes"].split(',')
ignoredSheetTag = config["DEFAULT"]["ignored_sheet_tags"].split(',')
targetFolder = config["DEFAULT"]["target_folder"]
source_language = config["DEFAULT"]["source_language"]

print("Downloading GoogleSheet... ", end="")
excel = load_excel(URL_TEMPLATE.format(SHEET_ID))
print("Done!")

output_dict = {
    "sourceLanguage": source_language,
    "strings": {},
    "version": "1.0"
}

for sheet_name in excel.sheet_names:
    if is_ignored_sheet(sheet_name, ignoredSheetTag):
        continue

    sheet = pd.read_excel(excel, sheet_name=sheet_name, dtype={"Key": str})

    for _, row in sheet.iterrows():
        original_key = get_key(sheet_name, row)

        # 先逐語言檢查每個 value 的 "%@" 數量，取最大值
        max_count = 0
        temp_values = {}
        for lang in languages:
            v = get_value(lang, row)
            temp_values[lang] = v
            c = v.count("%@")
            if c > max_count:
                max_count = c

        # 根據 max_count 來決定最終要用的 key
        if max_count > 0:
            # 例如 key='helloworld', max_count=2 => 'helloworld %@ %@'
            new_key = original_key + (" %@" * max_count)
        else:
            new_key = original_key

        # 若尚未建立該 key，就先初始化
        if new_key not in output_dict["strings"]:
            output_dict["strings"][new_key] = {
                "localizations": {}
            }

        # 接著將各語言 value 填入
        for lang in languages:
            if lang not in output_dict["strings"][new_key]["localizations"]:
                output_dict["strings"][new_key]["localizations"][lang] = {
                    "stringUnit": {
                        "state": "translated",  # 可依需求調整
                        "value": ""
                    }
                }

            output_dict["strings"][new_key]["localizations"][lang]["stringUnit"]["value"] = temp_values[lang]

os.makedirs(targetFolder, exist_ok=True)
output_file_path = os.path.join(targetFolder, "Localizable.xcstrings")

with open(output_file_path, "w", encoding="utf-8") as f:
    json.dump(output_dict, f, indent=2, ensure_ascii=False)

print(f"Output file: {output_file_path}")
print("All Done!")
