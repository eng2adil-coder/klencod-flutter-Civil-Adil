import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/project_model.dart';

class PdfService {
  static Future<void> exportProjectBoq({
    required ProjectModel project,
    required String engineerName,
    required String officeTitle,
  }) async {
    final fontData = await rootBundle.load('assets/fonts/DejaVuSans.ttf');
    final boldFontData = await rootBundle.load('assets/fonts/DejaVuSans-Bold.ttf');
    final ttf = pw.Font.ttf(fontData);
    final ttfBold = pw.Font.ttf(boldFontData);

    final pdf = pw.Document();
    final numFmt = NumberFormat('#,##0.##');
    final currLabel = project.currency == 'IQD' ? 'د.ع' : '\$';

    final navy = PdfColor.fromHex('#0F1D36');
    final gold = PdfColor.fromHex('#D4AC0D');
    final lightBg = PdfColor.fromHex('#F4F6F9');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: ttf, bold: ttfBold),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: navy,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Civil Adil',
                    style: pw.TextStyle(
                      color: gold,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    engineerName,
                    style: const pw.TextStyle(color: PdfColors.white, fontSize: 12),
                  ),
                  pw.Text(
                    officeTitle,
                    style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 9),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'جدول الكميات والتخمين (BOQ)',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'التاريخ: ${project.createdAt}',
                    style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: lightBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('المشروع: ${project.name}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                    pw.Text('المالك / العميل: ${project.clientName}',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('الموقع: ${project.location}',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('المساحة: ${numFmt.format(project.area)} م2',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            context: context,
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),
            headerDecoration: pw.BoxDecoration(color: navy),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerRight,
            headers: [
              'المجموع ($currLabel)',
              'سعر الوحدة',
              'الوحدة',
              'الكمية',
              'الفقرة والتفاصيل',
              'القسم',
              'ت',
            ],
            data: List.generate(project.items.length, (i) {
              final item = project.items[i];
              return [
                numFmt.format(item.totalPrice),
                numFmt.format(item.unitPrice),
                item.unit,
                numFmt.format(item.quantity),
                '${item.title}${item.details.isNotEmpty ? " (${item.details})" : ""}',
                item.category,
                '${i + 1}',
              ];
            }),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            alignment: pw.Alignment.centerLeft,
            child: pw.Container(
              width: 240,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: lightBg,
                border: pw.Border.all(color: navy),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${numFmt.format(project.subtotal)} $currLabel',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('المجموع الفرعي:', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${numFmt.format(project.contingencyAmount)} $currLabel',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('الاحتياط والأرباح (${project.contingencyPercent}%):',
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Divider(color: navy),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        '${numFmt.format(project.grandTotal)} $currLabel',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 12, color: navy),
                      ),
                      pw.Text(
                        'الإجمالي الكلي:',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 12, color: navy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Civil_Adil_${project.name}.pdf',
    );
  }
}
