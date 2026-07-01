# Esun Revenue Interview Project

依照題目文件整理為兩個專案：`.NET 6 Web API` 後端與 `Vue 3 + Vite` 前端。Vue 前端透過 HTTP API 與後端串接，不再由額外的 .NET Web 專案承載。

資料來源：`https://mopsfin.twse.com.tw/opendata/t187ap05_L.csv`

## 專案結構

```text
database/
  01_create_database.sql
  02_create_table.sql
  03_create_stored_procedures.sql
  04_seed_sample_data.sql
src/
  EsunRevenue.Api/
frontend/
  EsunRevenue.Vue/
tools/
  import-csv.ps1
```

## 資料庫

目標資料庫為 MSSQL，預設使用 SQL Server LocalDB：`(localdb)\MSSQLLocalDB`。

依序執行：

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -f 65001 -i database\01_create_database.sql
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -f 65001 -i database\02_create_table.sql
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -f 65001 -i database\03_create_stored_procedures.sql
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -f 65001 -i database\04_seed_sample_data.sql
```

資料表 `dbo.MonthlyRevenue` 欄位對應 CSV 原始欄位，並額外加入 `Id` 作為主鍵。

已建立：

- `PK_MonthlyRevenue`
- `UQ_MonthlyRevenue_ReportMonthCompany`
- `IX_MonthlyRevenue_CompanyCode`
- `dbo.usp_MonthlyRevenue_Insert`
- `dbo.usp_MonthlyRevenue_Select`

可選擇匯入官方 CSV 全量資料：

```powershell
pwsh .\tools\import-csv.ps1
```

## 後端 API

執行：

```powershell
dotnet run --project src\EsunRevenue.Api\EsunRevenue.Api.csproj
```

Swagger：`https://localhost:7065/swagger`

API：

- `GET /api/monthly-revenues`
- `GET /api/monthly-revenues?companyCode=2330`
- `POST /api/monthly-revenues`

API 使用 ADO.NET 呼叫 stored procedure，所有 SQL 參數皆用 `SqlParameter` 傳入，避免 SQL Injection。

加分項實作：

- Swagger
- Action Filter 全域例外處理與 Log
- MediatR
- AutoMapper

## 前端 Vue

安裝套件：

```powershell
npm --prefix=frontend/EsunRevenue.Vue install
```

可複製 `.env.example` 為 `.env` 後調整 API 位址：

```env
VITE_API_BASE_URL=http://localhost:5138
```

Vite 開發模式：

```powershell
npm --prefix=frontend/EsunRevenue.Vue run dev
```

Production build：

```powershell
npm --prefix=frontend/EsunRevenue.Vue run build
```

前端已使用：

- `computed`：查詢筆數、百分比欄位四捨五入至小數第 2 位
- `v-bind`：按鈕 disabled、樣式 class
- `v-on`：查詢與清空事件
- `v-if/v-show`：錯誤、載入、空資料狀態
- `v-for`：查詢結果表格
- `watch`：監看公司代號輸入
- `onMounted`：初次進入頁面查詢全部資料

## Build

```powershell
dotnet build EsunRevenueInterview.sln
npm --prefix=frontend/EsunRevenue.Vue run build
```
