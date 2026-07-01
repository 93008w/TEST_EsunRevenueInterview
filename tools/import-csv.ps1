param(
    [string]$ConnectionString = 'Server=(localdb)\MSSQLLocalDB;Database=EsunRevenueDb;Trusted_Connection=True;TrustServerCertificate=True',
    [string]$CsvUrl = 'https://mopsfin.twse.com.tw/opendata/t187ap05_L.csv',
    [string]$CsvPath = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($CsvPath)) {
    $CsvPath = Join-Path $env:TEMP 't187ap05_L.csv'
    Invoke-WebRequest -Uri $CsvUrl -OutFile $CsvPath
}

$rows = Import-Csv -LiteralPath $CsvPath
$connection = [System.Data.SqlClient.SqlConnection]::new($ConnectionString)
$connection.Open()

function Convert-DbValue {
    param(
        [AllowNull()][string]$Value,
        [string]$Kind
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return [DBNull]::Value
    }

    switch ($Kind) {
        'Int64' { return [Int64]::Parse($Value, [Globalization.CultureInfo]::InvariantCulture) }
        'Decimal' { return [Decimal]::Parse($Value, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture) }
        default { return $Value }
    }
}

function Add-Param {
    param(
        [System.Data.SqlClient.SqlCommand]$Command,
        [string]$Name,
        [System.Data.SqlDbType]$Type,
        [int]$Size,
        $Value
    )

    $parameter = $Command.Parameters.Add($Name, $Type, $Size)
    $parameter.Value = $Value
}

function Add-DecimalParam {
    param(
        [System.Data.SqlClient.SqlCommand]$Command,
        [string]$Name,
        $Value
    )

    $parameter = $Command.Parameters.Add($Name, [System.Data.SqlDbType]::Decimal)
    $parameter.Precision = 38
    $parameter.Scale = 18
    $parameter.Value = $Value
}

$inserted = 0
$skipped = 0

try {
    foreach ($row in $rows) {
        $command = $connection.CreateCommand()
        $command.CommandType = [System.Data.CommandType]::StoredProcedure
        $command.CommandText = 'dbo.usp_MonthlyRevenue_Insert'

        Add-Param $command '@ReportDate' ([System.Data.SqlDbType]::Char) 7 $row.'出表日期'
        Add-Param $command '@DataMonth' ([System.Data.SqlDbType]::Char) 5 $row.'資料年月'
        Add-Param $command '@CompanyCode' ([System.Data.SqlDbType]::NVarChar) 20 $row.'公司代號'
        Add-Param $command '@CompanyName' ([System.Data.SqlDbType]::NVarChar) 100 $row.'公司名稱'
        Add-Param $command '@Industry' ([System.Data.SqlDbType]::NVarChar) 100 $row.'產業別'
        Add-Param $command '@CurrentMonthRevenue' ([System.Data.SqlDbType]::BigInt) 0 (Convert-DbValue $row.'營業收入-當月營收' 'Int64')
        Add-Param $command '@PreviousMonthRevenue' ([System.Data.SqlDbType]::BigInt) 0 (Convert-DbValue $row.'營業收入-上月營收' 'Int64')
        Add-Param $command '@PreviousYearMonthRevenue' ([System.Data.SqlDbType]::BigInt) 0 (Convert-DbValue $row.'營業收入-去年當月營收' 'Int64')
        Add-DecimalParam $command '@MoMChangePercent' (Convert-DbValue $row.'營業收入-上月比較增減(%)' 'Decimal')
        Add-DecimalParam $command '@YoYChangePercent' (Convert-DbValue $row.'營業收入-去年同月增減(%)' 'Decimal')
        Add-Param $command '@CurrentMonthCumulativeRevenue' ([System.Data.SqlDbType]::BigInt) 0 (Convert-DbValue $row.'累計營業收入-當月累計營收' 'Int64')
        Add-Param $command '@PreviousYearCumulativeRevenue' ([System.Data.SqlDbType]::BigInt) 0 (Convert-DbValue $row.'累計營業收入-去年累計營收' 'Int64')
        Add-DecimalParam $command '@CumulativeChangePercent' (Convert-DbValue $row.'累計營業收入-前期比較增減(%)' 'Decimal')
        Add-Param $command '@Remark' ([System.Data.SqlDbType]::NVarChar) 1000 (Convert-DbValue $row.'備註' 'String')

        try {
            [void]$command.ExecuteScalar()
            $inserted++
        }
        catch [System.Data.SqlClient.SqlException] {
            if ($_.Exception.Number -eq 2601 -or $_.Exception.Number -eq 2627) {
                $skipped++
                continue
            }

            throw
        }
        finally {
            $command.Dispose()
        }
    }
}
finally {
    $connection.Dispose()
}

"Inserted: $inserted; Skipped duplicates: $skipped"
