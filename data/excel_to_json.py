import csv
import json

words = []

with open("ielts.csv", "r", encoding="utf-8-sig") as f:
    reader = csv.DictReader(f)

    for row in reader:

        word = {
            "word": row["英文单词"],
            "meaning": row["中文释义"]
        }

        if row["词性"]:
            word["partOfSpeech"] = row["词性"]

        if row["例句"]:
            word["example"] = row["例句"]

        if row["同义词"]:
            word["synonyms"] = row["同义词"]

        if row["反义词"]:
            word["antonyms"] = row["反义词"]

        if row["派生词"]:
            word["derivatives"] = row["派生词"]

        if row["搭配用法"]:
            word["collocations"] = row["搭配用法"]

        if row["挖空例句"]:
            word["clozeExample"] = row["挖空例句"]

        if row["例句翻译"]:
            word["exampleTranslation"] = row["例句翻译"]

        words.append(word)

with open("../assets/words/ielts.json", "w", encoding="utf-8") as f:
    json.dump(words, f, ensure_ascii=False, indent=2)

print(f"转换完成，共 {len(words)} 个单词")