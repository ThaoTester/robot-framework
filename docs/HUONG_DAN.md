# Hướng Dẫn Robot Framework - Select Menu Testing

## Mục Lục
1. [Cấu Trúc Project](#1-cấu-trúc-project)
2. [Giải Thích XPath Locators](#2-giải-thích-xpath-locators)
3. [Giải Thích Keywords](#3-giải-thích-keywords)
4. [Giải Thích Test Cases](#4-giải-thích-test-cases)
5. [Quy Trình Chạy Test](#5-quy-trình-chạy-test)

---

## 1. Cấu Trúc Project

```
combobox-robot/
├── tests/
│   └── test_case.robot          # File chứa test cases
├── resources/
│   ├── keyworks/
│   │   └── web_common.robot     # Keywords tái sử dụng
│   └── locators/
│       └── locators_common.robot # XPath locators
├── variables/
│   ├── global.robot             # Biến toàn cục (browser, timeout)
│   └── env/
│       └── dev.robot            # Biến môi trường (BASE_URL)
└── docs/
    └── HUONG_DAN.md             # File này
```

---

## 2. Giải Thích XPath Locators

### 2.1. React Select By Label

```xpath
//*[contains(text(),'${label}')]/following::*[contains(@class,'-control')][1]
```

**Phân tích:**

| Phần | Giải thích |
|------|------------|
| `//*` | Tìm bất kỳ element nào |
| `[contains(text(),'${label}')]` | Có chứa text là label (vd: "Select Value") |
| `/following::*` | Tìm tất cả elements PHÍA SAU trong document |
| `[contains(@class,'-control')]` | Có class chứa "-control" (React Select dùng class như `css-yk16xz-control`) |
| `[1]` | Lấy element đầu tiên tìm được |

**Tại sao dùng cách này?**
- React Select tạo class names động (vd: `css-abc123-control`)
- Phần `-control` là cố định, nên dùng `contains(@class,'-control')`
- Dùng `following::` vì label và dropdown không phải siblings trực tiếp

**Ví dụ trên trang:**
```html
<span>Select Value</span>           <!-- Label -->
<div class="css-2b097c-container">  <!-- Container -->
  <div class="css-yk16xz-control">  <!-- Đây là element cần tìm -->
    ...
  </div>
</div>
```

---

### 2.2. React Select Option

```xpath
//*[contains(@class,'-option')][contains(.,'${option_text}')]
```

**Phân tích:**

| Phần | Giải thích |
|------|------------|
| `//*` | Tìm bất kỳ element nào |
| `[contains(@class,'-option')]` | Có class chứa "-option" |
| `[contains(.,'${option_text}')]` | Chứa text option (`.` = current node và descendants) |

**Tại sao dùng `.` thay vì `text()`?**
- `text()` chỉ match text trực tiếp của element
- `.` match cả text trong child elements
- Một số option có nested elements bên trong

---

### 2.3. React Multiselect Input

```xpath
//*[contains(text(),'${label}')]/following::input[1]
```

**Phân tích:**

| Phần | Giải thích |
|------|------------|
| `//*[contains(text(),'${label}')]` | Tìm label text |
| `/following::input[1]` | Tìm thẻ `<input>` đầu tiên phía sau |

**Tại sao cần input riêng cho multiselect?**
- Sau khi chọn option, control hiển thị tags (selected items)
- Click vào control có thể click nhầm vào tag
- Input luôn tồn tại và có thể focus được

---

### 2.4. Native Select By Id

```xpath
id=${select_id}
```

**Đơn giản vì:**
- Native HTML `<select>` thường có attribute `id`
- Dùng `id` là cách nhanh và chính xác nhất

---

## 3. Giải Thích Keywords

### 3.1. Mở Browser và Navigate

```robot
Open Browser Session
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Context
    Set Browser Timeout    ${TIMEOUT}
    New Page
```

| Lệnh | Giải thích |
|------|------------|
| `New Browser` | Khởi tạo browser instance (chromium/firefox/webkit) |
| `headless=${HEADLESS}` | Chạy ẩn (true) hoặc hiện UI (false) |
| `New Context` | Tạo browser context mới (như incognito) |
| `Set Browser Timeout` | Đặt timeout mặc định cho tất cả operations |
| `New Page` | Mở tab/page mới |

---

### 3.2. Chọn Option trong React Select

```robot
I select ${option} in the ${label} dropdown
    ${dropdown_locator}=    React Select By Label    ${label}
    Scroll To Element    ${dropdown_locator}
    Wait For Elements State    ${dropdown_locator}    visible
    Click    ${dropdown_locator}
    ${option_locator}=    React Select Option    ${option}
    Wait For Elements State    ${option_locator}    visible
    Click    ${option_locator}
    Keyboard Key    press    Escape
```

**Quy trình:**

```
┌─────────────────────────────────────────────────────────┐
│ 1. Tạo locator cho dropdown dựa trên label              │
│    React Select By Label    ${label}                    │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 2. Scroll đến element (tránh bị che bởi header/footer)  │
│    Scroll To Element    ${dropdown_locator}             │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 3. Đợi element visible trước khi tương tác              │
│    Wait For Elements State    ${dropdown_locator}       │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 4. Click để mở dropdown menu                            │
│    Click    ${dropdown_locator}                         │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 5. Tạo locator cho option cần chọn                      │
│    React Select Option    ${option}                     │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 6. Đợi option visible (dropdown đã mở)                  │
│    Wait For Elements State    ${option_locator}         │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 7. Click chọn option                                    │
│    Click    ${option_locator}                           │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│ 8. Nhấn Escape để đóng dropdown (đảm bảo đóng)          │
│    Keyboard Key    press    Escape                      │
└─────────────────────────────────────────────────────────┘
```

---

### 3.3. Chọn Multiple Options trong React Multiselect

```robot
I select options in the ${label} multiselect dropdown
    [Arguments]    @{options}
    ${dropdown_locator}=    React Multiselect By Label    ${label}
    ${input_locator}=    React Multiselect Input By Label    ${label}
    Scroll To Element    ${dropdown_locator}
    Wait For Elements State    ${dropdown_locator}    visible
    FOR    ${option}    IN    @{options}
        Focus    ${input_locator}
        Keyboard Key    press    ArrowDown
        ${option_locator}=    React Select Option    ${option}
        Wait For Elements State    ${option_locator}    visible
        Click    ${option_locator}
    END
    Keyboard Key    press    Escape
```

**Điểm đặc biệt:**

| Kỹ thuật | Lý do |
|----------|-------|
| `@{options}` | Nhận list các options (vd: `Green    Blue`) |
| `Focus` thay vì `Click` | Tránh bị ads/overlay chặn click |
| `ArrowDown` | Mở dropdown menu bằng keyboard |
| Vòng lặp `FOR` | Lặp qua từng option để chọn |

---

### 3.4. Chọn trong Native HTML Select

```robot
I select ${option} in the native select ${select_id}
    ${locator}=    Native Select By Id    ${select_id}
    Wait For Elements State    ${locator}    visible
    Select Options By    ${locator}    text    ${option}
```

**Đơn giản hơn vì:**
- Browser library có sẵn keyword `Select Options By`
- Native select không cần click để mở menu

---

## 4. Giải Thích Test Cases

### 4.1. File test_case.robot

```robot
*** Settings ***
Resource    ../variables/env/dev.robot      # Import BASE_URL
Resource    ../variables/global.robot       # Import BROWSER, TIMEOUT
Resource    ../resources/keyworks/web_common.robot  # Import keywords

Suite Setup    Open Browser To Site         # Chạy 1 lần trước tất cả tests
Suite Teardown    Close Browser Session     # Chạy 1 lần sau tất cả tests
```

### 4.2. Test Case: Select Menu Test

```robot
Select Menu Test
    Go To Base    ${BASE_URL}

    # React Select đơn - chọn 1 option
    I select Group 1, option 1 in the Select Value dropdown
    I select Dr. in the Select One dropdown

    # Native HTML select
    I select Blue in the native select oldSelectMenu

    # React Multiselect - chọn nhiều options
    I select options in the Multiselect drop down multiselect dropdown    Green    Blue

    # Native HTML multiselect
    I select options in the native multiselect cars    Volvo    Audi
```

**Embedded Arguments:**

Keyword `I select ${option} in the ${label} dropdown` sử dụng embedded arguments:
- `${option}` = "Group 1, option 1"
- `${label}` = "Select Value"

Robot Framework tự động parse dựa trên pattern matching.

---

## 5. Quy Trình Chạy Test

### 5.1. Cài đặt môi trường

```bash
# Cài Python packages
pip install robotframework
pip install robotframework-browser

# Cài Playwright browsers
rfbrowser init
```

### 5.2. Chạy test

```bash
# Chạy tất cả tests trong folder
robot tests/

# Chạy file cụ thể
robot tests/test_case.robot

# Chạy với options
robot --outputdir results tests/test_case.robot
```

### 5.3. Quy trình thực thi

```
┌──────────────────────────────────────────────────────────────┐
│                    ROBOT FRAMEWORK                           │
└──────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────────┐
│ 1. PARSE: Đọc và parse các file .robot                       │
│    - Import Resources, Libraries                             │
│    - Parse Variables, Keywords, Test Cases                   │
└──────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────────┐
│ 2. SUITE SETUP: Open Browser To Site                         │
│    - Mở browser                                              │
│    - Navigate đến BASE_URL                                   │
└──────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────────┐
│ 3. RUN TEST CASES: Chạy từng test case                       │
│    ┌────────────────────────────────────────────────────┐    │
│    │ Test: Practice Form                                │    │
│    │   → Go To Base                                     │    │
│    │   → PASS/FAIL                                      │    │
│    └────────────────────────────────────────────────────┘    │
│    ┌────────────────────────────────────────────────────┐    │
│    │ Test: Select Menu Test                             │    │
│    │   → Go To Base                                     │    │
│    │   → I select... in... dropdown (multiple times)    │    │
│    │   → PASS/FAIL                                      │    │
│    └────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────────┐
│ 4. SUITE TEARDOWN: Close Browser Session                     │
│    - Đóng browser                                            │
└──────────────────────────────────────────────────────────────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────────┐
│ 5. GENERATE REPORTS:                                         │
│    - output.xml  (raw data)                                  │
│    - log.html    (chi tiết từng step)                        │
│    - report.html (tổng hợp kết quả)                          │
└──────────────────────────────────────────────────────────────┘
```

### 5.4. Đọc kết quả

**log.html** - Chi tiết từng bước:
- Xem được mỗi keyword làm gì
- Thời gian thực thi
- Screenshot khi fail
- Locator đã dùng

**report.html** - Tổng quan:
- Số test pass/fail
- Thống kê theo suite
- Biểu đồ kết quả

---

## 6. Tips & Best Practices

### 6.1. Viết XPath tốt

| Nên | Không nên |
|-----|-----------|
| `contains(@class,'-control')` | `@class='css-abc123-control'` (class động) |
| `/following::*[1]` | `/div/div/div` (quá specific) |
| `normalize-space(text())` | `text()` (có thể có whitespace) |

### 6.2. Xử lý dynamic elements

```robot
# Đợi element visible trước khi tương tác
Wait For Elements State    ${locator}    visible

# Scroll vào view
Scroll To Element    ${locator}

# Dùng Focus nếu Click bị chặn
Focus    ${locator}
Keyboard Key    press    Enter
```

### 6.3. Debug khi test fail

```robot
# Chụp screenshot
Take Screenshot    debug-screenshot

# In log
Log    Đang xử lý option: ${option}

# Tăng timeout tạm thời
Set Browser Timeout    30s
```

---

## 7. Tham Khảo

- [Robot Framework Documentation](https://robotframework.org/robotframework/)
- [Browser Library](https://robotframework-browser.org/)
- [XPath Tutorial](https://www.w3schools.com/xml/xpath_intro.asp)
- [DemoQA Select Menu](https://demoqa.com/select-menu)
