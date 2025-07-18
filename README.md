### 檢查未使用程式碼

#### Pre-Steps

- 安裝 `Periphery`

   ```
   brew install periphery
   ```

#### 使用方式

- choose scheme `Periphery` -> Run

### 語系檔匯入方式

#### 文檔路徑

[Excel Link](https://docs.google.com/spreadsheets/d/1G-Wk8S3osEvFxqhfltWJimTM92oS-cmFbQ7lf6UFrLw/)

#### **設定檔(config.ini)**

sheet_id: GOOGLE SHEET ID

ignored_sheet_tags: 若表單名稱包含這個欄位的字串則會跳過不轉檔，此欄位用```','```區隔

culture_codes: 需翻譯語系, 對應表格最上方欄位及匯出路徑，此欄位用```','```區隔

source_language: xcstring 預設的來源語言, 當沒有翻譯時會使用對應的語系

target_folder: 匯出位置根目錄

#### Pre-Steps

1. 要執行Python3要先去[下載](https://www.python.org/downloads/)及安裝
2. 安裝 `pip`

   ```
   curl https://bootstrap.pypa.io/get-pip.py | sudo python3
   ```

#### 調整文檔Steps

1. 調整/新增/修改文檔
2. XCode -> choose scheme i18n -> Run

