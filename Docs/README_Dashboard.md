# M08-002-001 — Dashboard Root Object RC1

## Mục tiêu

Commit này tạo `CNOAT_Dashboard`, root object của Dashboard Framework.

## Trách nhiệm

- Quản lý vòng đời Initialize/Shutdown.
- Đăng ký danh sách Page theo tên ổn định.
- Quản lý Active Page.
- Theo dõi Dirty State và Revision.
- Cung cấp điểm tích hợp `Render()` và `Update()`.

## Không thuộc phạm vi commit

- Không tạo Chart Object.
- Không chứa Widget.
- Không tính Layout.
- Không quản lý Theme.
- Không chứa dữ liệu Strategy.

## Public API

```cpp
bool Initialize();
bool Shutdown();
bool AddPage(string pageName);
bool SetActivePage(string pageName);
bool SetPageEnabled(string pageName,bool enabled);
bool Render();
bool Update();
string ActivePage();
int PageCount();
bool IsDirty();
ulong Revision();
string LastError();
```

## Quy tắc

- Tên Page được trim và chuyển thành chữ hoa.
- Không cho phép Page trùng tên.
- Page đầu tiên tự động trở thành Active Page.
- Không cho phép disable Active Page.
- Tối đa 16 Page trong RC1.
- `Update()` chỉ gọi `Render()` khi Dashboard dirty.

## Compile Gate

Compile:

`MQL5/Experts/NOAT/CompileTest/Test_M08_002_001_DashboardRoot_RC1.mq5`

## Runtime Gate

Chạy:

`MQL5/Experts/NOAT/Sandbox/NOAT_DashboardRootSandbox.mq5`

Sandbox chuyển Page mỗi 2 giây theo chuỗi:

`OVERVIEW → RISK → PNL-LOST → DEBUG → OVERVIEW`

## Trạng thái

- Architecture: PASS
- Source: READY
- Compile: WAITING USER METAEDITOR
- Runtime: WAITING USER MT5
- Freeze: NO
