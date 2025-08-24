// ScannerPage.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'receipt_api.dart';
import 'receipt_result.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final ImagePicker _picker = ImagePicker();
  bool _loading = false;

  static const int _userId = 1; // TODO: 로그인 연동 시 교체

  Future<void> _scanReceipt() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _loading = true);
      debugPrint("📝 OCR 생략, 직접 JSON 등록 시작");

      // 가이드 준수: ocrRaw는 null로 보냄
      final reg = await ReceiptApi.registerReceiptDirect(
        userId: _userId,
        storeName: "한돈당",          // TODO: 실제 인식/입력값으로 대체
        totalAmount: 217000,        // TODO: 실제 인식/입력값으로 대체
        categoryCode: "FRANCHISE",  // FRANCHISE / LOCAL / MARKET
        ocrRaw: null,               // ← 중요
      );

      debugPrint("✅ 등록 성공: receiptId=${reg.receiptId}");

      final item = await ReceiptApi.fetchReceiptById(
        userId: _userId,
        receiptId: reg.receiptId,
      );
      debugPrint("✅ 조회 성공: ${item?.storeName}");

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReceiptResultPage(
            registerResult: reg,
            receipt: item,
          ),
        ),
      );
    } catch (e, stack) {
      debugPrint("❌ 오류 발생: $e");
      debugPrint("STACKTRACE: $stack");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('처리에 실패했습니다: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("영수증 스캔 (테스트용)")),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : ElevatedButton(
          onPressed: _scanReceipt,
          child: const Text("갤러리에서 영수증 선택"),
        ),
      ),
    );
  }
}
