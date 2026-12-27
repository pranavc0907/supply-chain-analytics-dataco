// ============================================================================
// DataCo Supply Chain — Power Query (M) loader for dataco_cleaned.csv
// ----------------------------------------------------------------------------
// How to use in Power BI Desktop:
//   1. Home -> Transform data -> New Source -> Blank Query -> Advanced Editor
//   2. Paste this whole script, then click Done.
//   3. Set the parameter `DataFolder` (Manage Parameters) to the folder that
//      contains dataco_cleaned.csv, e.g. C:\path\to\repo\data\processed
//   4. Rename the query to `dataco_cleaned` (the DAX measures expect this name)
//      and click Close & Apply.
// ============================================================================
let
    // Change this in Manage Parameters, or edit the default here.
    DataFolder = "C:\path\to\supply-chain-analytics-dataco\data\processed",

    Source = Csv.Document(
        File.Contents(DataFolder & "\dataco_cleaned.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // Explicit types so measures aggregate correctly (no text-typed money).
    Typed = Table.TransformColumnTypes(Promoted, {
        {"order_id", Int64.Type},
        {"order_date", type datetime},
        {"shipping_date", type datetime},
        {"order_item_total", type number},
        {"order_profit_per_order", type number},
        {"is_late", Int64.Type},
        {"is_deliverable", Int64.Type},
        {"is_loss", Int64.Type},
        {"order_year", Int64.Type}
    }, "en-US"),

    // Keep only the columns the dashboard uses (faster model, smaller .pbix).
    Selected = Table.SelectColumns(Typed, {
        "order_id", "order_date", "order_month", "order_year",
        "order_region", "market", "category_name", "product_name",
        "customer_segment", "shipping_mode", "delivery_status",
        "order_item_total", "order_profit_per_order",
        "is_late", "is_deliverable", "is_loss"
    }, MissingField.UseNull)
in
    Selected
