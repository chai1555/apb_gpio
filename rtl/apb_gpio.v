// rtl for apb_gpio
module apb_gpio #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 32,
    parameter GPIO_WIDTH = 16
)(
    input  wire                     PCLK,
    input  wire                     PRESETn,

    // APB Interface
    input  wire [ADDR_WIDTH-1:0]    PADDR,
    input  wire                     PSEL,
    input  wire                     PENABLE,
    input  wire                     PWRITE,
    input  wire [DATA_WIDTH-1:0]    PWDATA,
    output reg  [DATA_WIDTH-1:0]    PRDATA,
    output wire                     PREADY,
    output wire                     PSLVERR,

    // GPIO Interface
    input  wire [GPIO_WIDTH-1:0]    GPIO_IN,
    output reg  [GPIO_WIDTH-1:0]    GPIO_OUT,
    output reg  [GPIO_WIDTH-1:0]    GPIO_OE
);

    // Register addresses
    localparam GPIO_DATA_ADDR = 8'h00;
    localparam GPIO_DIR_ADDR  = 8'h04;

    reg [GPIO_WIDTH-1:0] gpio_data_reg;
    reg [GPIO_WIDTH-1:0] gpio_dir_reg;

    wire apb_access;

    assign PREADY = 1'b1;
    assign PSLVERR = 1'b0;

    assign apb_access = PSEL && PENABLE;

    // APB Write Logic
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            gpio_data_reg <= {GPIO_WIDTH{1'b0}};
            gpio_dir_reg  <= {GPIO_WIDTH{1'b0}};
        end
        else if (apb_access && PWRITE) begin
            case (PADDR)
                GPIO_DATA_ADDR:
                    gpio_data_reg <= PWDATA[GPIO_WIDTH-1:0];

                GPIO_DIR_ADDR:
                    gpio_dir_reg <= PWDATA[GPIO_WIDTH-1:0];

                default: begin
                    // No register update
                end
            endcase
        end
    end

    // APB Read Logic
    always @(*) begin
        PRDATA = {DATA_WIDTH{1'b0}};

        if (apb_access && !PWRITE) begin
            case (PADDR)
                GPIO_DATA_ADDR:
                    PRDATA = {{(DATA_WIDTH-GPIO_WIDTH){1'b0}},
                              GPIO_IN};

                GPIO_DIR_ADDR:
                    PRDATA = {{(DATA_WIDTH-GPIO_WIDTH){1'b0}},
                              gpio_dir_reg};

                default:
                    PRDATA = {DATA_WIDTH{1'b0}};
            endcase
        end
    end

    // GPIO Output Logic
    always @(*) begin
        GPIO_OUT = gpio_data_reg & gpio_dir_reg;
        GPIO_OE  = gpio_dir_reg;
    end

endmodule
