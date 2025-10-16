from pathlib import Path
path = Path('Index.ets')
text = path.read_text()
text = text.replace("['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']", "['\\u5468\\u4e00', '\\u5468\\u4e8c', '\\u5468\\u4e09', '\\u5468\\u56db', '\\u5468\\u4e94', '\\u5468\\u516d', '\\u5468\\u65e5']")
path.write_text(text)
