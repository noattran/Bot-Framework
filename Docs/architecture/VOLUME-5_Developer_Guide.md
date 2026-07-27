# Volume 5 — Developer Guide

## Tạo strategy mới

1. Khai báo stable strategy identity.
2. Implement public Strategy API.
3. Chỉ đọc immutable context.
4. Trả intention, không gọi MT5 trade API.
5. Gắn decision trace cho mọi nhánh WAIT/BLOCK.
6. Viết CompileTest và RuntimeTest.
7. Tạo thin launcher.

## Tạo dashboard page

1. Đọc ViewModel.
2. Reuse object.
3. Không tự tính metric.
4. Không reset current page trên tick.
5. Hiển thị actual/threshold/reason.

## Tạo release package

1. Reset đúng baseline.
2. Add-only.
3. Sinh MANIFEST.
4. Compile/test.
5. Zip.
6. User compile trong MetaEditor.
7. Freeze sau log PASS.
