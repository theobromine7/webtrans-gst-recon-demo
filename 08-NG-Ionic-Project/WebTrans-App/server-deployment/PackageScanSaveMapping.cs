using System;
using System.Collections.Generic;
using System.Linq;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;

// Integrate into the existing graph converters AFTER permission/eligibility validation.
// Pass active, non-deleted records using the backend's existing DataState rules.
// This helper does not change delivery status or any date fields.
public static class PackageScanSaveMapping
{
    private static int Quantity(double? value)
    {
        if (!value.HasValue || double.IsNaN(value.Value) || double.IsInfinity(value.Value)
            || value.Value < 0 || value.Value > int.MaxValue || value.Value != Math.Truncate(value.Value))
            throw new InvalidOperationException("Invalid package quantity.");
        return (int)value.Value;
    }
    public static void MapGdm(IReadOnlyList<GdmScreenDetail> activeScreenRows,
        IReadOnlyList<GdmDetail> activeItemRows, GdmHead head, Action<GdmDetail> markItemUpdated, Action<GdmHead> markHeadUpdated)
    {
        if (activeScreenRows.GroupBy(r => r.DispatchedLr.Code).Any(g => g.Count() != 1))
            throw new InvalidOperationException("Duplicate CN detail.");
        foreach (var screen in activeScreenRows)
        {
            int cnId = int.Parse(screen.DispatchedLr.Code);
            int quantity = Quantity(screen.LrQuantity);
            if (screen.ScannedQty < 0 || screen.ScannedQty > quantity)
                throw new InvalidOperationException("Scanned quantity exceeds CN quantity.");
            var items = activeItemRows.Where(r => r.LrHeadRowId == cnId)
                .OrderBy(r => r.LrDetailsRowId).ThenBy(r => r.RowId).ToList();
            if (items.Sum(r => Quantity(r.LrItemQty)) != quantity)
                throw new InvalidOperationException("CN item quantities do not match its screen quantity.");
            int remaining = screen.ScannedQty;
            foreach (var item in items)
            {
                int count = Math.Min(remaining, Quantity(item.LrItemQty));
                item.ScannedQty = count;
                // A posted POCO may already contain this count but still be Read.
                // Every participating existing row must enter the ORM update graph.
                markItemUpdated(item); // Use existing ORM logic; preserve Create/Delete actions.
                remaining -= count;
            }
        }
        if (activeItemRows.Any(item => !activeScreenRows.Any(screen =>
                int.Parse(screen.DispatchedLr.Code) == item.LrHeadRowId)))
            throw new InvalidOperationException("Unmatched GDM item row.");
        int total = activeItemRows.Sum(r => r.ScannedQty);
        if (head.ScannedTotalQty != total) { head.ScannedTotalQty = total; markHeadUpdated(head); }
    }
    public static void MapDrs(IReadOnlyList<DRSDetail> activeRows, DRSHead head, Action<DRSHead> markHeadUpdated)
    {
        if (activeRows.GroupBy(r => r.DocumentID).Any(g => g.Count() != 1))
            throw new InvalidOperationException("Duplicate CN detail.");
        foreach (var row in activeRows)
            if (row.ScannedQty < 0 || row.ScannedQty > Quantity(row.LrQuantity))
                throw new InvalidOperationException("Scanned quantity exceeds CN quantity.");
        int total = activeRows.Sum(r => r.ScannedQty);
        if (head.ScannedTotalQty != total) { head.ScannedTotalQty = total; markHeadUpdated(head); }
    }

    public static void MapSettlement(IReadOnlyList<SettlementDetail> rows, SettlementHead head,
        Action<SettlementHead> markHeadUpdated)
    {
        foreach (var row in rows)
            if (row.ScannedQty < 0 || row.ScannedQty > Quantity(row.LrQuantity))
                throw new InvalidOperationException("Invalid Settlement scanned quantity.");
        int total = rows.Sum(r => r.ScannedQty);
        if (head.ScannedTotalQty != total) { head.ScannedTotalQty = total; markHeadUpdated(head); }
    }
    public static void MapLar(IReadOnlyList<LarDetail> rows, LarHead head,
        Action<LarHead> markHeadUpdated)
    {
        foreach (var row in rows)
            if (row.ScannedQty < 0 || row.ScannedQty > Quantity(row.qty_disp))
                throw new InvalidOperationException("Invalid LAR item scanned quantity.");
        int total = rows.Sum(r => r.ScannedQty);
        if (head.ScannedTotalQty != total) { head.ScannedTotalQty = total; markHeadUpdated(head); }
    }
}

