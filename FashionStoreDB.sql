USE master;
GO

IF DB_ID(N'FashionStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE FashionStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FashionStoreDB;
END
GO

CREATE DATABASE FashionStoreDB;
GO

USE FashionStoreDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================================================
   1. NGƯỜI DÙNG & PHÂN QUYỀN (USERS & ACCESS)
   ============================================================================ */

CREATE TABLE dbo.Roles (
    RoleId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Roles PRIMARY KEY,
    RoleName    NVARCHAR(50)      NOT NULL CONSTRAINT UQ_Roles_RoleName UNIQUE,
    Description NVARCHAR(255)     NULL
);
GO

CREATE TABLE dbo.Users (
    UserId       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    RoleId       INT               NOT NULL CONSTRAINT FK_Users_Roles REFERENCES dbo.Roles(RoleId),
    FullName     NVARCHAR(100)     NOT NULL,
    Email        NVARCHAR(150)     NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    Phone        NVARCHAR(20)      NULL,
    PasswordHash NVARCHAR(255)     NOT NULL,
    Gender       NVARCHAR(10)      NULL CONSTRAINT CK_Users_Gender CHECK (Gender IN (N'Nam', N'Nữ', N'Khác')),
    DateOfBirth  DATE              NULL,
    AvatarUrl    NVARCHAR(500)     NULL,
    IsActive     BIT               NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CreatedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSDATETIME()),
    UpdatedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_Users_UpdatedAt DEFAULT (SYSDATETIME())
);
GO

CREATE TABLE dbo.UserAddresses (
    AddressId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_UserAddresses PRIMARY KEY,
    UserId        INT               NOT NULL CONSTRAINT FK_UserAddresses_Users REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
    RecipientName NVARCHAR(100)     NOT NULL,
    Phone         NVARCHAR(20)      NOT NULL,
    Province      NVARCHAR(100)     NOT NULL,
    District      NVARCHAR(100)     NOT NULL,
    Ward          NVARCHAR(100)     NOT NULL,
    StreetAddress NVARCHAR(255)     NOT NULL,
    IsDefault     BIT               NOT NULL CONSTRAINT DF_UserAddresses_IsDefault DEFAULT (0),
    CreatedAt     DATETIME2(0)      NOT NULL CONSTRAINT DF_UserAddresses_CreatedAt DEFAULT (SYSDATETIME())
);
GO

/* ============================================================================
   2. DANH MỤC, THƯƠNG HIỆU & SẢN PHẨM THỜI TRANG (CATALOG & VARIANTS)
   ============================================================================ */

CREATE TABLE dbo.Categories (
    CategoryId       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
    ParentCategoryId INT               NULL CONSTRAINT FK_Categories_Parent REFERENCES dbo.Categories(CategoryId),
    CategoryName     NVARCHAR(100)     NOT NULL,
    Slug             NVARCHAR(120)     NOT NULL CONSTRAINT UQ_Categories_Slug UNIQUE,
    Description      NVARCHAR(500)     NULL,
    ImageUrl         NVARCHAR(500)     NULL,
    DisplayOrder     INT               NOT NULL CONSTRAINT DF_Categories_DisplayOrder DEFAULT (0),
    IsActive         BIT               NOT NULL CONSTRAINT DF_Categories_IsActive DEFAULT (1),
    CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_Categories_CreatedAt DEFAULT (SYSDATETIME())
);
GO

CREATE TABLE dbo.Brands (
    BrandId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Brands PRIMARY KEY,
    BrandName   NVARCHAR(100)     NOT NULL CONSTRAINT UQ_Brands_BrandName UNIQUE,
    Slug        NVARCHAR(120)     NOT NULL CONSTRAINT UQ_Brands_Slug UNIQUE,
    LogoUrl     NVARCHAR(500)     NULL,
    Description NVARCHAR(500)     NULL,
    IsActive    BIT               NOT NULL CONSTRAINT DF_Brands_IsActive DEFAULT (1)
);
GO

CREATE TABLE dbo.Products (
    ProductId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
    CategoryId       INT               NOT NULL CONSTRAINT FK_Products_Categories REFERENCES dbo.Categories(CategoryId),
    BrandId          INT               NULL CONSTRAINT FK_Products_Brands REFERENCES dbo.Brands(BrandId),
    ProductName      NVARCHAR(200)     NOT NULL,
    Slug             NVARCHAR(220)     NOT NULL CONSTRAINT UQ_Products_Slug UNIQUE,
    ShortDescription NVARCHAR(500)     NULL,
    Description      NVARCHAR(MAX)     NULL,
    Material         NVARCHAR(150)     NULL,
    GenderTarget     NVARCHAR(20)      NOT NULL CONSTRAINT DF_Products_GenderTarget DEFAULT (N'Unisex')
                                       CONSTRAINT CK_Products_GenderTarget CHECK (GenderTarget IN (N'Nam', N'Nữ', N'Unisex', N'Trẻ em')),
    BasePrice        DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_Products_BasePrice CHECK (BasePrice >= 0),
    SalePrice        DECIMAL(18, 2)    NULL,
    IsFeatured       BIT               NOT NULL CONSTRAINT DF_Products_IsFeatured DEFAULT (0),
    IsActive         BIT               NOT NULL CONSTRAINT DF_Products_IsActive DEFAULT (1),
    CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSDATETIME()),
    UpdatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_Products_UpdatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT CK_Products_SalePrice CHECK (SalePrice IS NULL OR (SalePrice >= 0 AND SalePrice <= BasePrice))
);
GO

CREATE TABLE dbo.Sizes (
    SizeId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Sizes PRIMARY KEY,
    SizeName  NVARCHAR(20)      NOT NULL CONSTRAINT UQ_Sizes_SizeName UNIQUE,
    SizeType  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Sizes_SizeType DEFAULT (N'Clothing'),
    SortOrder INT               NOT NULL CONSTRAINT DF_Sizes_SortOrder DEFAULT (0)
);
GO

CREATE TABLE dbo.Colors (
    ColorId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Colors PRIMARY KEY,
    ColorName NVARCHAR(50)      NOT NULL CONSTRAINT UQ_Colors_ColorName UNIQUE,
    HexCode   CHAR(7)           NULL
);
GO

CREATE TABLE dbo.ProductVariants (
    VariantId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProductVariants PRIMARY KEY,
    ProductId      INT               NOT NULL CONSTRAINT FK_ProductVariants_Products REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    SizeId         INT               NOT NULL CONSTRAINT FK_ProductVariants_Sizes REFERENCES dbo.Sizes(SizeId),
    ColorId        INT               NOT NULL CONSTRAINT FK_ProductVariants_Colors REFERENCES dbo.Colors(ColorId),
    SKU            NVARCHAR(60)      NOT NULL CONSTRAINT UQ_ProductVariants_SKU UNIQUE,
    Price          DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_ProductVariants_Price CHECK (Price >= 0),
    CompareAtPrice DECIMAL(18, 2)    NULL,
    StockQuantity  INT               NOT NULL CONSTRAINT DF_ProductVariants_StockQuantity DEFAULT (0)
                                     CONSTRAINT CK_ProductVariants_StockQuantity CHECK (StockQuantity >= 0),
    ImageUrl       NVARCHAR(500)     NULL,
    IsActive       BIT               NOT NULL CONSTRAINT DF_ProductVariants_IsActive DEFAULT (1),
    CONSTRAINT CK_ProductVariants_CompareAtPrice CHECK (CompareAtPrice IS NULL OR CompareAtPrice >= Price),
    CONSTRAINT UQ_ProductVariants_Product_Size_Color UNIQUE (ProductId, SizeId, ColorId)
);
GO

CREATE TABLE dbo.ProductImages (
    ImageId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProductImages PRIMARY KEY,
    ProductId    INT               NOT NULL CONSTRAINT FK_ProductImages_Products REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    ColorId      INT               NULL CONSTRAINT FK_ProductImages_Colors REFERENCES dbo.Colors(ColorId),
    ImageUrl     NVARCHAR(500)     NOT NULL,
    AltText      NVARCHAR(200)     NULL,
    IsPrimary    BIT               NOT NULL CONSTRAINT DF_ProductImages_IsPrimary DEFAULT (0),
    DisplayOrder INT               NOT NULL CONSTRAINT DF_ProductImages_DisplayOrder DEFAULT (0)
);
GO

/* ============================================================================
   3. GIỎ HÀNG & DANH SÁCH YÊU THÍCH (CART & WISHLIST)
   ============================================================================ */

CREATE TABLE dbo.Carts (
    CartId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Carts PRIMARY KEY,
    UserId    INT               NULL CONSTRAINT FK_Carts_Users REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
    SessionId NVARCHAR(100)     NULL,
    CreatedAt DATETIME2(0)      NOT NULL CONSTRAINT DF_Carts_CreatedAt DEFAULT (SYSDATETIME()),
    UpdatedAt DATETIME2(0)      NOT NULL CONSTRAINT DF_Carts_UpdatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT CK_Carts_Owner CHECK (UserId IS NOT NULL OR SessionId IS NOT NULL)
);
GO

CREATE UNIQUE INDEX UX_Carts_UserId
    ON dbo.Carts(UserId)
    WHERE UserId IS NOT NULL;
GO

CREATE TABLE dbo.CartItems (
    CartItemId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CartItems PRIMARY KEY,
    CartId     INT               NOT NULL CONSTRAINT FK_CartItems_Carts REFERENCES dbo.Carts(CartId) ON DELETE CASCADE,
    VariantId  INT               NOT NULL CONSTRAINT FK_CartItems_Variants REFERENCES dbo.ProductVariants(VariantId),
    Quantity   INT               NOT NULL CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0),
    AddedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_CartItems_AddedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_CartItems_Cart_Variant UNIQUE (CartId, VariantId)
);
GO

CREATE TABLE dbo.Wishlists (
    WishlistId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Wishlists PRIMARY KEY,
    UserId     INT               NOT NULL CONSTRAINT FK_Wishlists_Users REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
    ProductId  INT               NOT NULL CONSTRAINT FK_Wishlists_Products REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    CreatedAt  DATETIME2(0)      NOT NULL CONSTRAINT DF_Wishlists_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_Wishlists_User_Product UNIQUE (UserId, ProductId)
);
GO



CREATE TABLE dbo.Vouchers (
    VoucherId         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Vouchers PRIMARY KEY,
    Code              NVARCHAR(50)      NOT NULL CONSTRAINT UQ_Vouchers_Code UNIQUE,
    Description       NVARCHAR(255)     NULL,
    DiscountType      NVARCHAR(20)      NOT NULL CONSTRAINT CK_Vouchers_DiscountType CHECK (DiscountType IN (N'Percent', N'FixedAmount')),
    DiscountValue     DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_Vouchers_DiscountValue CHECK (DiscountValue > 0),
    MaxDiscountAmount DECIMAL(18, 2)    NULL     CONSTRAINT CK_Vouchers_MaxDiscount CHECK (MaxDiscountAmount IS NULL OR MaxDiscountAmount >= 0),
    MinOrderValue     DECIMAL(18, 2)    NOT NULL CONSTRAINT DF_Vouchers_MinOrderValue DEFAULT (0)
                                        CONSTRAINT CK_Vouchers_MinOrderValue CHECK (MinOrderValue >= 0),
    UsageLimit        INT               NULL     CONSTRAINT CK_Vouchers_UsageLimit CHECK (UsageLimit IS NULL OR UsageLimit > 0),
    UsedCount         INT               NOT NULL CONSTRAINT DF_Vouchers_UsedCount DEFAULT (0)
                                        CONSTRAINT CK_Vouchers_UsedCount CHECK (UsedCount >= 0),
    StartDate         DATETIME2(0)      NOT NULL,
    EndDate           DATETIME2(0)      NOT NULL,
    IsActive          BIT               NOT NULL CONSTRAINT DF_Vouchers_IsActive DEFAULT (1),
    CONSTRAINT CK_Vouchers_DateRange CHECK (EndDate > StartDate)
);
GO



CREATE TABLE dbo.Orders (
    OrderId         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
    OrderCode       NVARCHAR(30)      NOT NULL CONSTRAINT UQ_Orders_OrderCode UNIQUE,
    UserId          INT               NULL CONSTRAINT FK_Orders_Users REFERENCES dbo.Users(UserId),
    VoucherId       INT               NULL CONSTRAINT FK_Orders_Vouchers REFERENCES dbo.Vouchers(VoucherId),
    ShippingName    NVARCHAR(100)     NOT NULL,
    ShippingPhone   NVARCHAR(20)      NOT NULL,
    ShippingAddress NVARCHAR(500)     NOT NULL,
    Subtotal        DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_Orders_Subtotal CHECK (Subtotal >= 0),
    DiscountAmount  DECIMAL(18, 2)    NOT NULL CONSTRAINT DF_Orders_DiscountAmount DEFAULT (0)
                                      CONSTRAINT CK_Orders_DiscountAmount CHECK (DiscountAmount >= 0),
    ShippingFee     DECIMAL(18, 2)    NOT NULL CONSTRAINT DF_Orders_ShippingFee DEFAULT (0)
                                      CONSTRAINT CK_Orders_ShippingFee CHECK (ShippingFee >= 0),
    TotalAmount     DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
    OrderStatus     NVARCHAR(30)      NOT NULL CONSTRAINT DF_Orders_OrderStatus DEFAULT (N'Pending')
                                      CONSTRAINT CK_Orders_OrderStatus CHECK (OrderStatus IN (N'Pending', N'Confirmed', N'Packing', N'Shipping', N'Delivered', N'Cancelled', N'Returned')),
    PaymentStatus   NVARCHAR(30)      NOT NULL CONSTRAINT DF_Orders_PaymentStatus DEFAULT (N'Unpaid')
                                      CONSTRAINT CK_Orders_PaymentStatus CHECK (PaymentStatus IN (N'Unpaid', N'Paid', N'Refunded', N'Failed')),
    Note            NVARCHAR(500)     NULL,
    CreatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Orders_CreatedAt DEFAULT (SYSDATETIME()),
    UpdatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Orders_UpdatedAt DEFAULT (SYSDATETIME())
);
GO

CREATE TABLE dbo.OrderItems (
    OrderItemId         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItems PRIMARY KEY,
    OrderId             INT               NOT NULL CONSTRAINT FK_OrderItems_Orders REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    VariantId           INT               NOT NULL CONSTRAINT FK_OrderItems_Variants REFERENCES dbo.ProductVariants(VariantId),
    ProductNameSnapshot NVARCHAR(200)     NOT NULL,
    SizeNameSnapshot    NVARCHAR(20)      NOT NULL,
    ColorNameSnapshot   NVARCHAR(50)      NOT NULL,
    SKU                 NVARCHAR(60)      NOT NULL,
    UnitPrice           DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    Quantity            INT               NOT NULL CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    LineTotal           AS (UnitPrice * Quantity) PERSISTED
);
GO

CREATE TABLE dbo.Payments (
    PaymentId       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Payments PRIMARY KEY,
    OrderId         INT               NOT NULL CONSTRAINT FK_Payments_Orders REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    PaymentMethod   NVARCHAR(30)      NOT NULL CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN (N'COD', N'VNPay', N'MoMo', N'BankTransfer', N'CreditCard')),
    TransactionCode NVARCHAR(100)     NULL,
    Amount          DECIMAL(18, 2)    NOT NULL CONSTRAINT CK_Payments_Amount CHECK (Amount >= 0),
    PaymentStatus   NVARCHAR(30)      NOT NULL CONSTRAINT DF_Payments_Status DEFAULT (N'Pending')
                                      CONSTRAINT CK_Payments_Status CHECK (PaymentStatus IN (N'Pending', N'Completed', N'Failed', N'Refunded')),
    PaidAt          DATETIME2(0)      NULL,
    CreatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Payments_CreatedAt DEFAULT (SYSDATETIME())
);
GO

CREATE TABLE dbo.OrderStatusHistory (
    HistoryId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderStatusHistory PRIMARY KEY,
    OrderId   INT               NOT NULL CONSTRAINT FK_OrderStatusHistory_Orders REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    Status    NVARCHAR(30)      NOT NULL,
    Note      NVARCHAR(300)     NULL,
    ChangedBy INT               NULL CONSTRAINT FK_OrderStatusHistory_Users REFERENCES dbo.Users(UserId),
    ChangedAt DATETIME2(0)      NOT NULL CONSTRAINT DF_OrderStatusHistory_ChangedAt DEFAULT (SYSDATETIME())
);
GO



CREATE TABLE dbo.Reviews (
    ReviewId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reviews PRIMARY KEY,
    ProductId   INT               NOT NULL CONSTRAINT FK_Reviews_Products REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    UserId      INT               NOT NULL CONSTRAINT FK_Reviews_Users REFERENCES dbo.Users(UserId),
    OrderItemId INT               NULL CONSTRAINT FK_Reviews_OrderItems REFERENCES dbo.OrderItems(OrderItemId),
    Rating      TINYINT           NOT NULL CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5),
    Comment     NVARCHAR(1000)    NULL,
    IsApproved  BIT               NOT NULL CONSTRAINT DF_Reviews_IsApproved DEFAULT (1),
    CreatedAt   DATETIME2(0)      NOT NULL CONSTRAINT DF_Reviews_CreatedAt DEFAULT (SYSDATETIME())
);
GO



CREATE INDEX IX_UserAddresses_UserId        ON dbo.UserAddresses(UserId);
CREATE INDEX IX_Categories_ParentCategoryId ON dbo.Categories(ParentCategoryId);
CREATE INDEX IX_Products_CategoryId         ON dbo.Products(CategoryId, IsActive);
CREATE INDEX IX_Products_BrandId            ON dbo.Products(BrandId);
CREATE INDEX IX_ProductVariants_ProductId   ON dbo.ProductVariants(ProductId, IsActive);
CREATE INDEX IX_ProductImages_ProductId     ON dbo.ProductImages(ProductId, DisplayOrder);
CREATE INDEX IX_Orders_UserId_CreatedAt     ON dbo.Orders(UserId, CreatedAt DESC);
CREATE INDEX IX_Orders_OrderStatus          ON dbo.Orders(OrderStatus);
CREATE INDEX IX_OrderItems_OrderId          ON dbo.OrderItems(OrderId);
CREATE INDEX IX_Payments_OrderId            ON dbo.Payments(OrderId);
CREATE INDEX IX_Reviews_ProductId           ON dbo.Reviews(ProductId, IsApproved);
GO



CREATE OR ALTER VIEW dbo.vw_ProductCatalog AS
SELECT
    p.ProductId,
    p.ProductName,
    p.Slug,
    c.CategoryName,
    b.BrandName,
    p.GenderTarget,
    p.Material,
    p.BasePrice,
    p.SalePrice,
    MIN(pv.Price) AS MinVariantPrice,
    MAX(pv.Price) AS MaxVariantPrice,
    ISNULL(SUM(pv.StockQuantity), 0) AS TotalStock,
    ISNULL(r.AvgRating, 0) AS AvgRating,
    ISNULL(r.ReviewCount, 0) AS ReviewCount,
    p.IsFeatured,
    p.IsActive,
    p.CreatedAt
FROM dbo.Products p
JOIN dbo.Categories c ON p.CategoryId = c.CategoryId
LEFT JOIN dbo.Brands b ON p.BrandId = b.BrandId
LEFT JOIN dbo.ProductVariants pv ON p.ProductId = pv.ProductId AND pv.IsActive = 1
LEFT JOIN (
    SELECT ProductId,
           CAST(AVG(CAST(Rating AS DECIMAL(3,2))) AS DECIMAL(3,2)) AS AvgRating,
           COUNT(*) AS ReviewCount
    FROM dbo.Reviews
    WHERE IsApproved = 1
    GROUP BY ProductId
) r ON p.ProductId = r.ProductId
GROUP BY
    p.ProductId, p.ProductName, p.Slug, c.CategoryName, b.BrandName,
    p.GenderTarget, p.Material, p.BasePrice, p.SalePrice,
    r.AvgRating, r.ReviewCount, p.IsFeatured, p.IsActive, p.CreatedAt;
GO

CREATE OR ALTER VIEW dbo.vw_OrderSummary AS
SELECT
    o.OrderId,
    o.OrderCode,
    o.CreatedAt,
    u.FullName AS CustomerName,
    u.Email AS CustomerEmail,
    o.ShippingName,
    o.ShippingPhone,
    o.OrderStatus,
    o.PaymentStatus,
    v.Code AS VoucherCode,
    o.Subtotal,
    o.DiscountAmount,
    o.ShippingFee,
    o.TotalAmount,
    COUNT(oi.OrderItemId) AS LineCount,
    ISNULL(SUM(oi.Quantity), 0) AS TotalItems
FROM dbo.Orders o
LEFT JOIN dbo.Users u ON o.UserId = u.UserId
LEFT JOIN dbo.Vouchers v ON o.VoucherId = v.VoucherId
LEFT JOIN dbo.OrderItems oi ON o.OrderId = oi.OrderId
GROUP BY
    o.OrderId, o.OrderCode, o.CreatedAt, u.FullName, u.Email,
    o.ShippingName, o.ShippingPhone, o.OrderStatus, o.PaymentStatus,
    v.Code, o.Subtotal, o.DiscountAmount, o.ShippingFee, o.TotalAmount;
GO

/* 9. DỮ LIỆU MẪU (SAMPLE SEED DATA */

INSERT INTO dbo.Roles (RoleName, Description)
VALUES
    (N'Admin',    N'Quản trị viên toàn hệ thống'),
    (N'Staff',    N'Nhân viên quản lý đơn hàng và sản phẩm'),
    (N'Customer', N'Khách hàng mua sắm');

INSERT INTO dbo.Users (RoleId, FullName, Email, Phone, PasswordHash, Gender)
VALUES
    (1, N'Nguyễn Quản Trị', N'admin@fashionstore.vn',    N'0901000001', N'HASH_ADMIN_DEMO', N'Nam'),
    (2, N'Trần Nhân Viên',  N'staff@fashionstore.vn',    N'0901000002', N'HASH_STAFF_DEMO', N'Nữ'),
    (3, N'Lê Minh Anh',     N'minhanh@example.com',      N'0912345678', N'HASH_USER1_DEMO', N'Nữ'),
    (3, N'Phạm Quốc Bảo',   N'quocbao@example.com',      N'0987654321', N'HASH_USER2_DEMO', N'Nam');

INSERT INTO dbo.UserAddresses (UserId, RecipientName, Phone, Province, District, Ward, StreetAddress, IsDefault)
VALUES
    (3, N'Lê Minh Anh',   N'0912345678', N'TP. Hồ Chí Minh', N'Quận 1',        N'Phường Bến Nghé', N'123 Lê Lợi', 1),
    (4, N'Phạm Quốc Bảo', N'0987654321', N'Hà Nội',          N'Quận Cầu Giấy', N'Phường Dịch Vọng', N'45 Xuân Thủy', 1);

-- Danh mục cha
INSERT INTO dbo.Categories (ParentCategoryId, CategoryName, Slug, Description, DisplayOrder)
VALUES
    (NULL, N'Thời trang Nam', N'thoi-trang-nam', N'Quần áo thời trang dành cho nam giới', 1),
    (NULL, N'Thời trang Nữ',  N'thoi-trang-nu',  N'Quần áo thời trang dành cho nữ giới', 2),
    (NULL, N'Phụ kiện',       N'phu-kien',       N'Túi xách, mũ nón, thắt lưng', 3);

-- Danh mục con
INSERT INTO dbo.Categories (ParentCategoryId, CategoryName, Slug, Description, DisplayOrder)
VALUES
    (1, N'Áo Thun & Polo Nam', N'ao-thun-polo-nam', N'Áo thun, áo polo nam cao cấp', 1),
    (1, N'Quần Jeans Nam',     N'quan-jeans-nam',   N'Quần jeans slim-fit, regular nam', 2),
    (2, N'Váy & Đầm Nữ',       N'vay-dam-nu',       N'Đầm công sở, đầm dự tiệc, váy dạo phố', 1),
    (2, N'Áo Sơ Mi Nữ',        N'ao-so-mi-nu',      N'Áo sơ mi kiểu, sơ mi lụa nữ', 2);

INSERT INTO dbo.Brands (BrandName, Slug, Description)
VALUES
    (N'UrbanWear',   N'urbanwear',   N'Thương hiệu thời trang ứng dụng hiện đại'),
    (N'LinenStudio', N'linenstudio', N'Thời trang tối giản chất liệu tự nhiên'),
    (N'DenimLab',    N'denimlab',    N'Chuyên các dòng sản phẩm denim cao cấp');

INSERT INTO dbo.Sizes (SizeName, SizeType, SortOrder)
VALUES
    (N'S',  N'Clothing', 1),
    (N'M',  N'Clothing', 2),
    (N'L',  N'Clothing', 3),
    (N'XL', N'Clothing', 4),
    (N'29', N'Pants',    5),
    (N'30', N'Pants',    6),
    (N'31', N'Pants',    7),
    (N'32', N'Pants',    8);

INSERT INTO dbo.Colors (ColorName, HexCode)
VALUES
    (N'Đen',       '#000000'),
    (N'Trắng',     '#FFFFFF'),
    (N'Xanh Navy', '#1B2A4A'),
    (N'Be',        '#E8DCC4'),
    (N'Xanh Jeans','#3B5998');

INSERT INTO dbo.Products (CategoryId, BrandId, ProductName, Slug, ShortDescription, Material, GenderTarget, BasePrice, SalePrice, IsFeatured)
VALUES
    (4, 1, N'Áo Polo Nam Cotton Pique',     N'ao-polo-nam-cotton-pique',     N'Áo polo phom Regular thoáng mát, thấm hút mồ hôi', N'100% Cotton Pique', N'Nam', 390000, 329000, 1),
    (5, 3, N'Quần Jeans Nam Slim-Fit',      N'quan-jeans-nam-slim-fit',      N'Quần jeans co giãn nhẹ, tôn dáng trẻ trung',       N'98% Cotton, 2% Spandex', N'Nam', 650000, 590000, 1),
    (6, 2, N'Đầm Midi Linen Dáng Suông',    N'dam-midi-linen-dang-suong',    N'Đầm midi chất liệu linen thoáng nhẹ cho mùa hè',   N'100% Linen tự nhiên', N'Nữ',  720000, 649000, 1);

INSERT INTO dbo.ProductVariants (ProductId, SizeId, ColorId, SKU, Price, CompareAtPrice, StockQuantity)
VALUES
    (1, 2, 1, N'POLO-UW-DEN-M',   329000, 390000, 25),
    (1, 3, 1, N'POLO-UW-DEN-L',   329000, 390000, 18),
    (1, 2, 3, N'POLO-UW-NAVY-M',  329000, 390000, 30),
    (2, 6, 5, N'JEANS-DL-XANH-30',590000, 650000, 15),
    (2, 7, 5, N'JEANS-DL-XANH-31',590000, 650000, 20),
    (3, 1, 4, N'DAM-LS-BE-S',     649000, 720000, 12),
    (3, 2, 4, N'DAM-LS-BE-M',     649000, 720000, 10),
    (3, 2, 2, N'DAM-LS-TRANG-M',  649000, 720000, 8);

INSERT INTO dbo.ProductImages (ProductId, ColorId, ImageUrl, AltText, IsPrimary, DisplayOrder)
VALUES
    (1, 1, N'/images/products/polo-den-1.jpg',   N'Áo Polo Nam màu đen', 1, 1),
    (1, 3, N'/images/products/polo-navy-1.jpg',  N'Áo Polo Nam màu xanh navy', 0, 2),
    (2, 5, N'/images/products/jeans-xanh-1.jpg', N'Quần Jeans Nam xanh', 1, 1),
    (3, 4, N'/images/products/dam-be-1.jpg',     N'Đầm Midi Linen màu be', 1, 1);

INSERT INTO dbo.Vouchers (Code, Description, DiscountType, DiscountValue, MaxDiscountAmount, MinOrderValue, UsageLimit, UsedCount, StartDate, EndDate)
VALUES
    (N'WELCOME10', N'Giảm 10% tối đa 100k cho đơn từ 500k', N'Percent',     10,    100000, 500000, 500, 1, '2026-01-01', '2026-12-31'),
    (N'FREESHIP30',N'Giảm trực tiếp 30k phí vận chuyển',    N'FixedAmount', 30000, NULL,   300000, 1000,0, '2026-01-01', '2026-12-31');

-- Giỏ hàng mẫu
INSERT INTO dbo.Carts (UserId) VALUES (4);
INSERT INTO dbo.CartItems (CartId, VariantId, Quantity) VALUES (1, 1, 2);

-- Yêu thích mẫu
INSERT INTO dbo.Wishlists (UserId, ProductId) VALUES (3, 3), (4, 2);

-- Đơn hàng mẫu
INSERT INTO dbo.Orders (OrderCode, UserId, VoucherId, ShippingName, ShippingPhone, ShippingAddress, Subtotal, DiscountAmount, ShippingFee, TotalAmount, OrderStatus, PaymentStatus, Note)
VALUES
    (N'ORD-20261206-0001', 3, 1, N'Lê Minh Anh', N'0912345678', N'123 Lê Lợi, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', 649000, 64900, 30000, 614100, N'Delivered', N'Paid', N'Giao giờ hành chính');

INSERT INTO dbo.OrderItems (OrderId, VariantId, ProductNameSnapshot, SizeNameSnapshot, ColorNameSnapshot, SKU, UnitPrice, Quantity)
VALUES
    (1, 6, N'Đầm Midi Linen Dáng Suông', N'S', N'Be', N'DAM-LS-BE-S', 649000, 1);

INSERT INTO dbo.Payments (OrderId, PaymentMethod, TransactionCode, Amount, PaymentStatus, PaidAt)
VALUES
    (1, N'VNPay', N'VNP202612060001', 614100, N'Completed', SYSDATETIME());

INSERT INTO dbo.OrderStatusHistory (OrderId, Status, Note, ChangedBy)
VALUES
    (1, N'Pending',   N'Khách hàng đặt đơn thành công', 3),
    (1, N'Confirmed', N'Nhân viên xác nhận đơn hàng',   2),
    (1, N'Shipping',  N'Đã bàn giao cho đơn vị vận chuyển', 2),
    (1, N'Delivered', N'Giao hàng thành công', 2);

INSERT INTO dbo.Reviews (ProductId, UserId, OrderItemId, Rating, Comment)
VALUES
    (3, 3, 1, 5, N'Vải linen rất mát, đường may đẹp, đúng form như mô tả!');
GO
