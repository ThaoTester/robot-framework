# Hướng Dẫn Chi Tiết Robot Framework - Select Menu Testing

## Phần 1: Kiến Thức Nền Tảng

### 1.1. Robot Framework là gì?

Robot Framework là một framework tự động hóa testing dựa trên **keyword-driven** approach.

**Keyword-driven nghĩa là:**
```
Thay vì viết code phức tạp:
    driver.find_element(By.XPATH, "//button").click()

Bạn viết keyword dễ đọc:
    Click    //button
```

**Cấu trúc file .robot:**
```robot
*** Settings ***      # Cấu hình: import libraries, resources
*** Variables ***     # Khai báo biến
*** Keywords ***      # Định nghĩa keywords tái sử dụng
*** Test Cases ***    # Các test cases
```

---

### 1.2. Browser Library là gì?

Browser Library là thư viện để tự động hóa browser, được xây dựng trên **Playwright**.

**So sánh với SeleniumLibrary:**

| Tiêu chí | SeleniumLibrary | Browser Library |
|----------|-----------------|-----------------|
| Engine | Selenium WebDriver | Playwright |
| Tốc độ | Chậm hơn | Nhanh hơn |
| Auto-wait | Không có | Có sẵn |
| Network control | Hạn chế | Mạnh mẽ |
| Syntax | `Open Browser` | `New Browser` |

---

### 1.3. XPath là gì?

XPath (XML Path Language) là ngôn ngữ để tìm kiếm elements trong HTML/XML.

**Cấu trúc cơ bản:**
```
/   : Bắt đầu từ root, tìm con trực tiếp
//  : Tìm ở bất kỳ đâu trong document
.   : Node hiện tại
..  : Node cha
@   : Attribute
```

**Ví dụ HTML:**
```html
<html>
  <body>
    <div class="container">
      <span id="label">Hello</span>
      <button class="btn primary">Click me</button>
    </div>
  </body>
</html>
```

**Các cách tìm button:**
```xpath
//button                           → Tìm tất cả button
//button[@class='btn primary']     → Button có class chính xác
//button[contains(@class,'btn')]   → Button có class chứa 'btn'
//button[text()='Click me']        → Button có text chính xác
//span[@id='label']/following-sibling::button  → Button sau span#label
```

---

## Phần 2: Cấu Trúc Project Chi Tiết

### 2.1. Sơ đồ cấu trúc

```
combobox-robot/
│
├── tests/                          # LAYER 1: Test Cases
│   └── test_case.robot             # Chứa các test scenarios
│
├── resources/                      # LAYER 2: Keywords & Locators
│   ├── keyworks/
│   │   └── web_common.robot        # Business keywords (hành động)
│   └── locators/
│       └── locators_common.robot   # Element locators (vị trí)
│
├── variables/                      # LAYER 3: Configuration
│   ├── global.robot                # Cấu hình chung
│   └── env/
│       └── dev.robot               # Cấu hình môi trường dev
│
└── docs/                           # Documentation
    └── HUONG_DAN_CHI_TIET.md
```

### 2.2. Tại sao phân layer như vậy?

**Nguyên tắc: Separation of Concerns (Tách biệt trách nhiệm)**

```
┌─────────────────────────────────────────────────────────────┐
│ LAYER 1: TEST CASES                                         │
│ ─────────────────────                                       │
│ Trả lời: "TEST CÁI GÌ?"                                     │
│                                                             │
│ Ví dụ: Kiểm tra chọn option trong dropdown                  │
│        Kiểm tra multiselect hoạt động đúng                  │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ sử dụng
                           ▼
┌─────────────────────────────────────────────────────────────┐
│ LAYER 2: KEYWORDS                                           │
│ ─────────────────────                                       │
│ Trả lời: "LÀM NHƯ THẾ NÀO?"                                 │
│                                                             │
│ Ví dụ: Click dropdown → Đợi menu mở → Click option          │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ sử dụng
                           ▼
┌─────────────────────────────────────────────────────────────┐
│ LAYER 2: LOCATORS                                           │
│ ─────────────────────                                       │
│ Trả lời: "Ở ĐÂU?"                                           │
│                                                             │
│ Ví dụ: Dropdown nằm ở XPath nào? Option có class gì?        │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ sử dụng
                           ▼
┌─────────────────────────────────────────────────────────────┐
│ LAYER 3: VARIABLES                                          │
│ ─────────────────────                                       │
│ Trả lời: "CẤU HÌNH GÌ?"                                     │
│                                                             │
│ Ví dụ: URL là gì? Timeout bao lâu? Browser nào?             │
└─────────────────────────────────────────────────────────────┘
```

**Lợi ích:**
- **Dễ bảo trì**: UI thay đổi → chỉ sửa locators
- **Tái sử dụng**: 1 keyword dùng cho nhiều test cases
- **Dễ đọc**: Test case đọc như tiếng Anh tự nhiên

---

## Phần 3: Giải Thích Từng File Chi Tiết

### 3.1. File: variables/global.robot

```robot
*** Variables ***
${BROWSER}     chromium
${HEADLESS}    false
${TIMEOUT}     10s
```

**Giải thích từng biến:**

| Biến | Giá trị | Ý nghĩa |
|------|---------|---------|
| `${BROWSER}` | `chromium` | Loại browser: chromium, firefox, webkit |
| `${HEADLESS}` | `false` | `false` = hiện UI, `true` = chạy ẩn (nhanh hơn) |
| `${TIMEOUT}` | `10s` | Thời gian chờ tối đa cho mỗi thao tác |

**Cú pháp biến trong Robot Framework:**
```robot
${TEN_BIEN}    # Biến scalar (1 giá trị)
@{TEN_LIST}    # Biến list (nhiều giá trị)
&{TEN_DICT}    # Biến dictionary (key-value)
```

---

### 3.2. File: variables/env/dev.robot

```robot
*** Variables ***
${BASE_URL}    https://demoqa.com/select-menu
```

**Tại sao tách riêng env?**

Khi có nhiều môi trường:
```
variables/env/
├── dev.robot      # ${BASE_URL} = https://dev.example.com
├── staging.robot  # ${BASE_URL} = https://staging.example.com
└── prod.robot     # ${BASE_URL} = https://example.com
```

Chạy test với môi trường khác:
```bash
robot --variablefile variables/env/staging.robot tests/
```

---

### 3.3. File: resources/locators/locators_common.robot

#### 3.3.1. Input By Placeholder

```robot
Input By Placeholder
    [Arguments]    ${placeholder}
    ${locator}=    Set Variable    xpath=//input[contains(@placeholder, '${placeholder}')]
    RETURN    ${locator}
```

**Phân tích từng dòng:**

```robot
Input By Placeholder                    # Tên keyword
    [Arguments]    ${placeholder}       # Nhận tham số đầu vào
    ${locator}=    Set Variable    ...  # Gán giá trị cho biến
    RETURN    ${locator}                # Trả về giá trị
```

**Phân tích XPath:**
```xpath
//input[contains(@placeholder, '${placeholder}')]
│  │              │            │
│  │              │            └── Giá trị cần tìm (vd: "Enter name")
│  │              └── Attribute placeholder
│  └── Thẻ input
└── Tìm ở bất kỳ đâu trong document
```

**Ví dụ sử dụng:**
```robot
# HTML: <input placeholder="Enter your name" />
${locator}=    Input By Placeholder    Enter your name
# Kết quả: xpath=//input[contains(@placeholder, 'Enter your name')]
```

---

#### 3.3.2. React Select By Label (QUAN TRỌNG)

```robot
React Select By Label
    [Documentation]    Trả về locator cho React Select dropdown dựa trên label text
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//*[contains(text(),'${label}')]/following::*[contains(@class,'-control')][1]
    RETURN    ${locator}
```

**Đây là locator phức tạp nhất, hãy phân tích kỹ:**

**Bước 1: Hiểu cấu trúc HTML của React Select**

```html
<!-- Cấu trúc thực tế trên demoqa.com -->
<div class="row">
    <div class="col">
        <span class="mb-3">Select Value</span>      <!-- LABEL -->
    </div>
</div>
<div class="row">
    <div class="col">
        <div class=" css-2b097c-container">          <!-- Container -->
            <div class=" css-yk16xz-control">        <!-- CONTROL (cần click) -->
                <div class=" css-1hwfws3">
                    <div class=" css-1uccc91-singleValue">
                        Select Option                 <!-- Placeholder -->
                    </div>
                </div>
                <div class=" css-1wy0on6">
                    <span class=" css-1okebmr-indicatorSeparator"></span>
                    <div class=" css-tlfecz-indicatorContainer">
                        <!-- Dropdown arrow -->
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
```

**Bước 2: Phân tích XPath**

```xpath
//*[contains(text(),'${label}')]/following::*[contains(@class,'-control')][1]
```

Chia nhỏ thành từng phần:

```
PHẦN 1: //*[contains(text(),'${label}')]
─────────────────────────────────────────
//*                    → Tìm BẤT KỲ element nào
[contains(            → Điều kiện: chứa
  text(),             → Text trực tiếp của element
  '${label}'          → Giá trị label (vd: 'Select Value')
)]

Kết quả: Tìm được <span>Select Value</span>
```

```
PHẦN 2: /following::*
──────────────────────
/following::          → XPath Axis: tìm TẤT CẢ elements PHÍA SAU
                        trong document order (không phải chỉ siblings)
*                     → Bất kỳ element nào

Hình dung:
    <span>Select Value</span>  ← Đang ở đây
    ↓ following:: tìm tất cả elements phía dưới ↓
    <div class="container">
    <div class="css-xxx-control">  ← Tìm thấy
    <div class="css-xxx-menu">
    ...
```

```
PHẦN 3: [contains(@class,'-control')]
─────────────────────────────────────
[contains(            → Điều kiện: chứa
  @class,             → Attribute class
  '-control'          → Chuỗi '-control'
)]

Tại sao dùng '-control' mà không dùng class đầy đủ?
─────────────────────────────────────────────────────
React Select tạo class ĐỘNG:
  - css-yk16xz-control  (có thể thay đổi)
  - css-abc123-control  (có thể thay đổi)
  - nhưng luôn có '-control' ở cuối!

Nên dùng contains(@class,'-control') để match tất cả.
```

```
PHẦN 4: [1]
───────────
[1]                   → Lấy element ĐẦU TIÊN trong kết quả

Tại sao cần [1]?
────────────────
following:: có thể tìm được NHIỀU elements có '-control'.
[1] đảm bảo chỉ lấy element gần nhất (đầu tiên).
```

**Bước 3: Hình dung quá trình tìm kiếm**

```
Document HTML:
┌────────────────────────────────────────────────────────┐
│  <span>Select Value</span>          ← BƯỚC 1: Tìm label│
│  ...                                                   │
│  <div class="css-yk16xz-control">   ← BƯỚC 2: following│
│  ...                                   + contains      │
│  <div class="css-abc-control">      ← (bỏ qua vì [1]) │
│  ...                                                   │
└────────────────────────────────────────────────────────┘

Kết quả cuối cùng: <div class="css-yk16xz-control">
```

---

#### 3.3.3. React Select Option

```robot
React Select Option
    [Documentation]    Trả về locator cho option trong React Select dropdown
    [Arguments]    ${option_text}
    ${locator}=    Set Variable    xpath=//*[contains(@class,'-option')][contains(.,'${option_text}')]
    RETURN    ${locator}
```

**Cấu trúc HTML khi dropdown mở:**

```html
<div class=" css-26l3qy-menu">                          <!-- Menu container -->
    <div class=" css-4ljt47-MenuList">                  <!-- Menu list -->
        <div class=" css-1n7v3ny-option">Group 1</div>  <!-- Group header -->
        <div class=" css-yt9ioa-option">                <!-- OPTION -->
            Group 1, option 1
        </div>
        <div class=" css-yt9ioa-option">                <!-- OPTION -->
            Group 1, option 2
        </div>
    </div>
</div>
```

**Phân tích XPath:**

```xpath
//*[contains(@class,'-option')][contains(.,'${option_text}')]
```

```
PHẦN 1: //*[contains(@class,'-option')]
───────────────────────────────────────
Tìm element có class chứa '-option'
(vd: css-yt9ioa-option)

PHẦN 2: [contains(.,'${option_text}')]
──────────────────────────────────────
[contains(            → Điều kiện: chứa
  .,                  → DẤU CHẤM = current node VÀ tất cả descendants
  '${option_text}'    → Text cần tìm
)]

TẠI SAO DÙNG . THAY VÌ text()?
──────────────────────────────
text()  → Chỉ match text TRỰC TIẾP của element
.       → Match text của element VÀ tất cả con cháu

Ví dụ HTML:
<div class="option">
    <span>Group 1, </span>
    <span>option 1</span>
</div>

- text() không tìm được (vì text nằm trong <span>)
- . tìm được (vì match cả nội dung con)
```

---

#### 3.3.4. Native Select By Id

```robot
Native Select By Id
    [Documentation]    Trả về locator cho native HTML select element
    [Arguments]    ${select_id}
    ${locator}=    Set Variable    id=${select_id}
    RETURN    ${locator}
```

**Đơn giản vì native select có ID:**

```html
<select id="oldSelectMenu">
    <option value="blue">Blue</option>
    <option value="red">Red</option>
</select>
```

**Locator `id=oldSelectMenu` tương đương:**
- XPath: `//select[@id='oldSelectMenu']`
- CSS: `#oldSelectMenu`

---

#### 3.3.5. React Multiselect Input By Label

```robot
React Multiselect Input By Label
    [Documentation]    Trả về locator cho input của React Select multiselect
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//*[contains(text(),'${label}')]/following::input[1]
    RETURN    ${locator}
```

**Tại sao cần locator riêng cho Multiselect?**

**Trước khi chọn:**
```html
<div class="css-xxx-control">
    <div class="css-xxx-valueContainer">
        <div class="css-xxx-placeholder">Select...</div>
        <input id="react-select-4-input" />     <!-- INPUT ẩn -->
    </div>
</div>
```

**Sau khi chọn "Green":**
```html
<div class="css-xxx-control">
    <div class="css-xxx-valueContainer">
        <div class="css-xxx-multiValue">        <!-- TAG mới xuất hiện -->
            <div>Green</div>
            <div class="css-xxx-remove">×</div> <!-- Nút xóa -->
        </div>
        <input id="react-select-4-input" />     <!-- INPUT vẫn còn -->
    </div>
</div>
```

**Vấn đề khi click vào control:**
```
Click vào control có thể:
├── Click vào tag "Green" → Không mở dropdown
├── Click vào nút "×" → Xóa selection
└── Click vào vùng trống → Mở dropdown (mong muốn)

GIẢI PHÁP: Focus vào INPUT (luôn tồn tại và ổn định)
```

---

### 3.4. File: resources/keyworks/web_common.robot

#### 3.4.1. Open Browser Session

```robot
Open Browser Session
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Context
    Set Browser Timeout    ${TIMEOUT}
    New Page
```

**Giải thích chi tiết từng lệnh:**

```robot
New Browser    ${BROWSER}    headless=${HEADLESS}
│              │             │
│              │             └── headless=false → Hiện UI
│              │                 headless=true  → Chạy ẩn
│              └── Browser type: chromium/firefox/webkit
└── Keyword của Browser Library: Khởi tạo browser instance
```

```robot
New Context
│
└── Tạo browser context mới
    - Như mở cửa sổ Incognito
    - Cookies, cache riêng biệt
    - Mỗi context độc lập với nhau
```

```robot
Set Browser Timeout    ${TIMEOUT}
│                      │
│                      └── 10s (từ global.robot)
└── Đặt timeout mặc định cho TẤT CẢ operations
    - Click timeout
    - Wait timeout
    - Navigation timeout
```

```robot
New Page
│
└── Mở tab mới trong context
    - 1 Context có thể có nhiều Pages (tabs)
    - Mỗi Page là 1 tab browser
```

**Hierarchy trong Playwright/Browser Library:**
```
Browser
├── Context 1 (như Incognito window)
│   ├── Page 1 (Tab 1)
│   └── Page 2 (Tab 2)
└── Context 2 (Incognito window khác)
    └── Page 1 (Tab 1)
```

---

#### 3.4.2. I select ${option} in the ${label} dropdown

```robot
I select ${option} in the ${label} dropdown
    [Documentation]    Chọn option trong React Select dropdown
    ${dropdown_locator}=    React Select By Label    ${label}
    Scroll To Element    ${dropdown_locator}
    Wait For Elements State    ${dropdown_locator}    visible
    Click    ${dropdown_locator}
    ${option_locator}=    React Select Option    ${option}
    Wait For Elements State    ${option_locator}    visible
    Click    ${option_locator}
    Keyboard Key    press    Escape
```

**Đây là Embedded Arguments - Giải thích chi tiết:**

```robot
I select ${option} in the ${label} dropdown
        │                  │
        │                  └── Biến ${label} được extract từ tên
        └── Biến ${option} được extract từ tên

Khi gọi:
    I select Group 1, option 1 in the Select Value dropdown
             └──────────────┘       └────────────┘
                   │                      │
                   │                      └── ${label} = "Select Value"
                   └── ${option} = "Group 1, option 1"
```

**Phân tích từng bước thực thi:**

```
BƯỚC 1: Tạo locator cho dropdown
────────────────────────────────
${dropdown_locator}=    React Select By Label    ${label}
│                       │                        │
│                       │                        └── "Select Value"
│                       └── Gọi keyword đã định nghĩa
└── Gán kết quả vào biến

Kết quả: ${dropdown_locator} = "xpath=//*[contains(text(),'Select Value')]/following::*[contains(@class,'-control')][1]"
```

```
BƯỚC 2: Scroll element vào view
───────────────────────────────
Scroll To Element    ${dropdown_locator}

Tại sao cần scroll?
├── Element có thể nằm ngoài viewport (màn hình hiện tại)
├── Ads/header cố định có thể che element
└── Đảm bảo element nhìn thấy được trước khi click
```

```
BƯỚC 3: Đợi element visible
───────────────────────────
Wait For Elements State    ${dropdown_locator}    visible

Các state có thể đợi:
├── visible     → Element hiển thị trên trang
├── hidden      → Element ẩn
├── attached    → Element tồn tại trong DOM
├── detached    → Element không còn trong DOM
├── enabled     → Element không bị disabled
└── disabled    → Element bị disabled
```

```
BƯỚC 4: Click mở dropdown
─────────────────────────
Click    ${dropdown_locator}

Sau khi click, dropdown menu sẽ xuất hiện:
┌─────────────────────┐
│ Select Option    ▼  │  ← Control (đã click)
├─────────────────────┤
│ Group 1, option 1   │  ← Menu xuất hiện
│ Group 1, option 2   │
│ Group 2, option 1   │
└─────────────────────┘
```

```
BƯỚC 5: Tạo locator cho option
──────────────────────────────
${option_locator}=    React Select Option    ${option}

Kết quả: ${option_locator} = "xpath=//*[contains(@class,'-option')][contains(.,'Group 1, option 1')]"
```

```
BƯỚC 6: Đợi option xuất hiện
────────────────────────────
Wait For Elements State    ${option_locator}    visible

Tại sao cần đợi?
├── Menu có animation (fade in)
├── Options có thể load async
└── Đảm bảo option sẵn sàng để click
```

```
BƯỚC 7: Click chọn option
─────────────────────────
Click    ${option_locator}

Sau khi click:
┌─────────────────────────┐
│ Group 1, option 1    ▼  │  ← Hiển thị selection
└─────────────────────────┘
   (Menu đã đóng)
```

```
BƯỚC 8: Nhấn Escape để đóng
───────────────────────────
Keyboard Key    press    Escape

Tại sao cần Escape?
├── Đôi khi menu không tự đóng sau khi chọn
├── Đảm bảo menu đóng trước khi thao tác tiếp
└── Tránh menu che phủ element khác
```

---

#### 3.4.3. I select options in the ${label} multiselect dropdown

```robot
I select options in the ${label} multiselect dropdown
    [Documentation]    Chọn nhiều options trong React Select multiselect dropdown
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

**Giải thích [Arguments] @{options}:**

```robot
[Arguments]    @{options}
               │
               └── @ = LIST argument (nhận nhiều giá trị)

Khi gọi:
    I select options in the ... dropdown    Green    Blue    Red
                                            │        │       │
                                            └────────┴───────┘
                                            @{options} = ["Green", "Blue", "Red"]
```

**Giải thích vòng lặp FOR:**

```robot
FOR    ${option}    IN    @{options}
│      │            │     │
│      │            │     └── List để iterate
│      │            └── Keyword IN
│      └── Biến loop (mỗi vòng = 1 phần tử)
└── Bắt đầu loop

    # Thân vòng lặp (thụt vào 4 spaces)
    Focus    ${input_locator}
    ...

END    ← Kết thúc loop
```

**Tại sao dùng Focus + ArrowDown thay vì Click?**

```
VẤN ĐỀ: Ads trên trang demoqa.com chặn click
─────────────────────────────────────────────

Khi click:
┌────────────────────────────────────────┐
│  ┌──────────────────────────────────┐  │
│  │       QUẢNG CÁO (fixed)          │  │ ← Che phủ element
│  └──────────────────────────────────┘  │
│                                        │
│  ┌──────────────────────┐              │
│  │ Multiselect dropdown │ ← Bị che    │
│  └──────────────────────┘              │
└────────────────────────────────────────┘

Click bị intercept bởi ad → Timeout error

GIẢI PHÁP: Focus + Keyboard
───────────────────────────
Focus    ${input_locator}      # Focus không cần "thấy" element
Keyboard Key    press    ArrowDown    # Mở menu bằng phím

Focus hoạt động ở DOM level, không cần element visible trên UI.
```

---

#### 3.4.4. I select options in the native multiselect

```robot
I select options in the native multiselect ${select_id}
    [Documentation]    Chọn nhiều options trong native HTML multiselect
    [Arguments]    @{options}
    ${locator}=    Native Select By Id    ${select_id}
    Scroll To Element    ${locator}
    Wait For Elements State    ${locator}    visible
    Select Options By    ${locator}    text    @{options}
```

**Select Options By - Keyword có sẵn của Browser Library:**

```robot
Select Options By    ${locator}    text    @{options}
│                    │             │       │
│                    │             │       └── Danh sách values cần chọn
│                    │             └── Chọn theo: text/value/index/label
│                    └── Locator của <select>
└── Keyword của Browser Library

Các cách chọn:
├── text    → Theo text hiển thị: "Volvo", "Audi"
├── value   → Theo attribute value: "volvo", "audi"
├── index   → Theo index: 0, 1, 2
└── label   → Theo label attribute
```

---

### 3.5. File: tests/test_case.robot

```robot
*** Settings ***
Resource    ../variables/env/dev.robot
Resource    ../variables/global.robot
Resource    ../resources/keyworks/web_common.robot

Suite Setup    Open Browser To Site
Suite Teardown    Close Browser Session
```

**Giải thích Settings:**

```robot
Resource    ../variables/env/dev.robot
│           │
│           └── Đường dẫn tương đối từ file hiện tại
│               ../ = lên 1 cấp (từ tests/ lên combobox-robot/)
└── Import file resource (variables, keywords)
```

```robot
Suite Setup    Open Browser To Site
│              │
│              └── Keyword sẽ chạy
└── Chạy 1 LẦN trước TẤT CẢ test cases trong suite

Suite Teardown    Close Browser Session
│                 │
│                 └── Keyword sẽ chạy
└── Chạy 1 LẦN sau TẤT CẢ test cases trong suite
```

**So sánh Setup/Teardown:**

| Loại | Khi nào chạy | Dùng khi |
|------|--------------|----------|
| Suite Setup | 1 lần trước tất cả tests | Mở browser, login |
| Suite Teardown | 1 lần sau tất cả tests | Đóng browser, cleanup |
| Test Setup | Trước MỖI test case | Reset state |
| Test Teardown | Sau MỖI test case | Screenshot khi fail |

---

**Giải thích Test Cases:**

```robot
*** Test Cases ***
Practice Form
    Go To Base    ${BASE_URL}
```

```
Test case đơn giản:
├── Tên: "Practice Form"
└── Steps:
    └── Navigate đến ${BASE_URL}
```

```robot
Select Menu Test
    Go To Base    ${BASE_URL}
    # React Select dropdown
    I select Group 1, option 1 in the Select Value dropdown
    I select Dr. in the Select One dropdown
    # Native HTML select
    I select Blue in the native select oldSelectMenu
    # React Multiselect dropdown
    I select options in the Multiselect drop down multiselect dropdown    Green    Blue
    # Native HTML multiselect
    I select options in the native multiselect cars    Volvo    Audi
```

**Phân tích flow:**

```
┌─────────────────────────────────────────────────────────────────┐
│ SELECT MENU TEST                                                │
└─────────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┴─────────────────────┐
        ▼                                           │
┌───────────────────┐                               │
│ Go To Base        │ Navigate đến demoqa.com      │
└───────────────────┘                               │
        │                                           │
        ▼                                           │
┌───────────────────────────────────────────────────┤
│ REACT SELECT (Single)                             │
├───────────────────────────────────────────────────┤
│ 1. Select Value dropdown                          │
│    └── Chọn "Group 1, option 1"                   │
│                                                   │
│ 2. Select One dropdown                            │
│    └── Chọn "Dr."                                 │
└───────────────────────────────────────────────────┘
        │
        ▼
┌───────────────────────────────────────────────────┐
│ NATIVE HTML SELECT                                │
├───────────────────────────────────────────────────┤
│ 3. oldSelectMenu                                  │
│    └── Chọn "Blue"                                │
└───────────────────────────────────────────────────┘
        │
        ▼
┌───────────────────────────────────────────────────┐
│ REACT MULTISELECT                                 │
├───────────────────────────────────────────────────┤
│ 4. Multiselect drop down                          │
│    └── Chọn "Green" và "Blue"                     │
└───────────────────────────────────────────────────┘
        │
        ▼
┌───────────────────────────────────────────────────┐
│ NATIVE HTML MULTISELECT                           │
├───────────────────────────────────────────────────┤
│ 5. cars (id)                                      │
│    └── Chọn "Volvo" và "Audi"                     │
└───────────────────────────────────────────────────┘
        │
        ▼
┌───────────────────┐
│ TEST PASS/FAIL    │
└───────────────────┘
```

---

## Phần 4: Quy Trình Chạy Test Chi Tiết

### 4.1. Cài đặt môi trường

```bash
# Bước 1: Cài Python (nếu chưa có)
# Download từ python.org

# Bước 2: Cài Robot Framework
pip install robotframework

# Bước 3: Cài Browser Library
pip install robotframework-browser

# Bước 4: Cài Playwright browsers (QUAN TRỌNG!)
rfbrowser init

# Lệnh này sẽ download:
# - Chromium
# - Firefox
# - WebKit (Safari engine)
```

### 4.2. Các cách chạy test

```bash
# Chạy tất cả tests trong folder
robot tests/

# Chạy 1 file cụ thể
robot tests/test_case.robot

# Chạy 1 test case cụ thể
robot --test "Select Menu Test" tests/

# Chạy với output folder riêng
robot --outputdir results tests/

# Chạy với biến từ command line
robot --variable BROWSER:firefox tests/

# Chạy với môi trường khác
robot --variablefile variables/env/staging.robot tests/

# Chạy headless (không hiện browser)
robot --variable HEADLESS:true tests/
```

### 4.3. Quy trình thực thi chi tiết

```
┌──────────────────────────────────────────────────────────────────┐
│                     ROBOT FRAMEWORK ENGINE                        │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ PHASE 1: PARSING                                                  │
│ ─────────────────                                                 │
│                                                                   │
│ 1.1. Đọc file test_case.robot                                     │
│      ├── Parse *** Settings ***                                   │
│      ├── Parse *** Variables ***                                  │
│      ├── Parse *** Keywords ***                                   │
│      └── Parse *** Test Cases ***                                 │
│                                                                   │
│ 1.2. Import Resources                                             │
│      ├── dev.robot → ${BASE_URL}                                  │
│      ├── global.robot → ${BROWSER}, ${HEADLESS}, ${TIMEOUT}       │
│      └── web_common.robot → Keywords                              │
│                                                                   │
│ 1.3. Import Libraries                                             │
│      └── Browser → Playwright keywords                            │
│                                                                   │
│ 1.4. Validate syntax                                              │
│      └── Kiểm tra lỗi cú pháp, keyword không tồn tại              │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ PHASE 2: SUITE SETUP                                              │
│ ────────────────────                                              │
│                                                                   │
│ Chạy: Open Browser To Site                                        │
│       │                                                           │
│       ├── Open Browser Session                                    │
│       │   ├── New Browser chromium headless=false                 │
│       │   │   └── Khởi động Chromium browser                      │
│       │   ├── New Context                                         │
│       │   │   └── Tạo browser context mới                         │
│       │   ├── Set Browser Timeout 10s                             │
│       │   │   └── Đặt timeout mặc định                            │
│       │   └── New Page                                            │
│       │       └── Mở tab mới                                      │
│       │                                                           │
│       └── Go To Base ${BASE_URL}                                  │
│           └── Navigate đến https://demoqa.com/select-menu         │
│                                                                   │
│ Nếu FAIL → Tất cả tests bị SKIP                                   │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ PHASE 3: EXECUTE TEST CASES                                       │
│ ───────────────────────────                                       │
│                                                                   │
│ ┌────────────────────────────────────────────────────────────┐   │
│ │ TEST 1: Practice Form                                       │   │
│ │ ─────────────────────                                       │   │
│ │ Steps:                                                      │   │
│ │   1. Go To Base ${BASE_URL}                                 │   │
│ │      └── Navigate (có thể đã ở URL này)                     │   │
│ │                                                             │   │
│ │ Result: PASS (không có assertion fail)                      │   │
│ └────────────────────────────────────────────────────────────┘   │
│                              │                                    │
│                              ▼                                    │
│ ┌────────────────────────────────────────────────────────────┐   │
│ │ TEST 2: Select Menu Test                                    │   │
│ │ ────────────────────────                                    │   │
│ │ Steps:                                                      │   │
│ │   1. Go To Base ${BASE_URL}                                 │   │
│ │   2. I select Group 1, option 1 in the Select Value...      │   │
│ │      ├── React Select By Label "Select Value"               │   │
│ │      ├── Scroll To Element                                  │   │
│ │      ├── Wait For Elements State visible                    │   │
│ │      ├── Click dropdown                                     │   │
│ │      ├── React Select Option "Group 1, option 1"            │   │
│ │      ├── Wait For Elements State visible                    │   │
│ │      ├── Click option                                       │   │
│ │      └── Keyboard Key press Escape                          │   │
│ │   3. I select Dr. in the Select One dropdown                │   │
│ │      └── (tương tự bước 2)                                  │   │
│ │   4. I select Blue in the native select oldSelectMenu       │   │
│ │      └── Select Options By text Blue                        │   │
│ │   5. I select options in the... multiselect... Green Blue   │   │
│ │      └── FOR loop: Focus → ArrowDown → Click (x2)           │   │
│ │   6. I select options in the native multiselect cars...     │   │
│ │      └── Select Options By text Volvo Audi                  │   │
│ │                                                             │   │
│ │ Result: PASS (tất cả steps thành công)                      │   │
│ └────────────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ PHASE 4: SUITE TEARDOWN                                           │
│ ───────────────────────                                           │
│                                                                   │
│ Chạy: Close Browser Session                                       │
│       ├── Sleep 3s (đợi xem kết quả)                              │
│       └── Close Browser                                           │
│           └── Đóng browser và cleanup                             │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ PHASE 5: GENERATE REPORTS                                         │
│ ─────────────────────────                                         │
│                                                                   │
│ output.xml                                                        │
│ └── Raw XML data của test execution                               │
│     └── Dùng để generate reports hoặc integrate với CI/CD         │
│                                                                   │
│ log.html                                                          │
│ └── Chi tiết từng keyword đã chạy                                 │
│     ├── Thời gian thực thi                                        │
│     ├── Arguments và return values                                │
│     ├── Screenshots (nếu có)                                      │
│     └── Error messages và stack traces                            │
│                                                                   │
│ report.html                                                       │
│ └── Tổng hợp kết quả                                              │
│     ├── Số test pass/fail                                         │
│     ├── Tỷ lệ thành công                                          │
│     ├── Thời gian tổng cộng                                       │
│     └── Statistics theo tag/suite                                 │
└──────────────────────────────────────────────────────────────────┘
```

### 4.4. Đọc hiểu Reports

**log.html - Đọc chi tiết:**

```
┌─────────────────────────────────────────────────────────────────┐
│ LOG.HTML                                                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│ Test Case                                                        │
│ └── Select Menu Test [PASS]                                      │
│     ├── Go To Base                                    00:00:02   │
│     │   └── Navigating to https://demoqa.com/select-menu         │
│     │                                                            │
│     ├── I select Group 1, option 1 in the Select...  00:00:03   │
│     │   ├── ${dropdown_locator} = React Select By Label          │
│     │   │   └── Return: xpath=//*[contains(text(),'Select...     │
│     │   ├── Scroll To Element                                    │
│     │   ├── Wait For Elements State visible                      │
│     │   │   └── Element is visible                               │
│     │   ├── Click                                                │
│     │   │   └── Clicked element matching xpath=//*...            │
│     │   ├── ${option_locator} = React Select Option              │
│     │   ├── Wait For Elements State visible                      │
│     │   ├── Click                                                │
│     │   └── Keyboard Key press Escape                            │
│     │                                                            │
│     └── ... (các steps tiếp theo)                                │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘

Khi có lỗi:
┌─────────────────────────────────────────────────────────────────┐
│     ├── Click                                        [FAIL]      │
│     │   └── TimeoutError: locator.click: Timeout 10000ms         │
│     │       exceeded.                                            │
│     │       Call log:                                            │
│     │         - waiting for locator('xpath=...')                 │
│     │         - <div> intercepts pointer events     ← Nguyên nhân│
│     │                                                            │
│     │   [Screenshot: fail-screenshot-1.png]         ← Hình chụp  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Phần 5: Troubleshooting - Xử Lý Lỗi Thường Gặp

### 5.1. Timeout Error

**Lỗi:**
```
TimeoutError: locator.waitFor: Timeout 10000ms exceeded.
```

**Nguyên nhân và giải pháp:**

| Nguyên nhân | Giải pháp |
|-------------|-----------|
| Element chưa load | Tăng timeout: `Set Browser Timeout    30s` |
| XPath sai | Kiểm tra XPath trên browser DevTools |
| Element bị ẩn | Thêm `Scroll To Element` |
| Trang load chậm | Thêm `Wait For Load State    networkidle` |

### 5.2. Element Intercepts Pointer Events

**Lỗi:**
```
<div> intercepts pointer events
```

**Nguyên nhân:** Có element khác (ads, popup, overlay) che phủ.

**Giải pháp:**
```robot
# Cách 1: Dùng Focus thay Click
Focus    ${locator}
Keyboard Key    press    Enter

# Cách 2: Scroll để tránh fixed header/footer
Scroll To Element    ${locator}
Sleep    500ms
Click    ${locator}

# Cách 3: Đóng popup/ads trước
Click    xpath=//button[@class='close-ad']
```

### 5.3. Strict Mode Violation

**Lỗi:**
```
strict mode violation: locator resolved to 3 elements
```

**Nguyên nhân:** XPath match nhiều elements.

**Giải pháp:**
```robot
# Thêm [1] để lấy element đầu tiên
${locator}=    Set Variable    xpath=(//div[@class='item'])[1]

# Hoặc làm XPath specific hơn
${locator}=    Set Variable    xpath=//div[@id='unique-id']//div[@class='item']
```

### 5.4. Navigation Timeout

**Lỗi:**
```
page.goto: Timeout 10000ms exceeded
```

**Nguyên nhân:** Trang load quá chậm.

**Giải pháp:**
```robot
# Tăng timeout cho navigation
Set Browser Timeout    60s
Go To    ${url}

# Hoặc không đợi load hoàn toàn
Go To    ${url}    wait_until=domcontentloaded
```

---

## Phần 6: Best Practices

### 6.1. Viết XPath tốt

```robot
# TỐT: Dùng contains cho dynamic classes
xpath=//*[contains(@class,'-control')]

# KHÔNG TỐT: Dùng class đầy đủ (có thể thay đổi)
xpath=//*[@class='css-yk16xz-control']

# TỐT: Dùng ID nếu có
xpath=//button[@id='submit-btn']

# KHÔNG TỐT: Dùng index position (dễ break)
xpath=//div[3]/button[2]

# TỐT: Dùng text content
xpath=//button[contains(text(),'Submit')]

# KHÔNG TỐT: Quá nhiều levels
xpath=//div/div/div/div/button
```

### 6.2. Tổ chức code

```robot
# TỐT: Tách locators riêng file
# locators_common.robot
My Button Locator
    RETURN    xpath=//button[@id='my-btn']

# web_common.robot
Click My Button
    ${locator}=    My Button Locator
    Click    ${locator}

# KHÔNG TỐT: Hardcode locator trong keyword
Click My Button
    Click    xpath=//button[@id='my-btn']    # Khó maintain
```

### 6.3. Đặt tên keyword

```robot
# TỐT: Tên mô tả hành động rõ ràng
I select ${option} in the ${label} dropdown
User logs in with ${username} and ${password}
Verify order total is ${amount}

# KHÔNG TỐT: Tên không rõ ràng
Do Select    ${option}    ${label}
Login    ${u}    ${p}
Check    ${x}
```

---

## Phần 7: Bài Tập Thực Hành

### Bài 1: Thêm test case mới
Tạo test case kiểm tra:
- Chọn "Another root option" trong Select Value
- Verify giá trị đã chọn

### Bài 2: Viết keyword mới
Tạo keyword `I verify ${value} is selected in the ${label} dropdown`

### Bài 3: Xử lý lỗi
Thêm error handling:
- Screenshot khi fail
- Retry logic

---

## Tài Liệu Tham Khảo

1. **Robot Framework**
   - [User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
   - [Built-in Keywords](https://robotframework.org/robotframework/latest/libraries/BuiltIn.html)

2. **Browser Library**
   - [Documentation](https://marketsquare.github.io/robotframework-browser/Browser.html)
   - [Keyword Reference](https://robotframework-browser.org/)

3. **XPath**
   - [W3Schools XPath Tutorial](https://www.w3schools.com/xml/xpath_intro.asp)
   - [XPath Cheat Sheet](https://devhints.io/xpath)

4. **Playwright**
   - [Locators Guide](https://playwright.dev/docs/locators)
   - [Auto-waiting](https://playwright.dev/docs/actionability)
