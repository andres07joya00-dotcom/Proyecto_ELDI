`timescale 1ns/1ps
module tb_checks;
    reg CLK = 0;
    always #5 CLK = ~CLK;
    reg [7:0] pixel = 0;
    wire [4:0] column;
    wire [2:0] row;
    mapeo_matriz mapping(.Indice_pixel(pixel), .Columna(column), .Fila(row));

    reg state = 0;
    reg [2:0] switches = 0;
    wire [23:0] color;
    selector_color #(.Brillo(8'h40)) colors(
        .CLK(CLK), .Estado(state), .Interruptores(switches), .Color(color)
    );

    localparam integer CPB = 868;
    reg RX = 1;
    wire [7:0] data;
    wire valid;
    integer received = 0;
    uart_rx #(.Clks_por_bit(CPB)) receiver(.CLK(CLK), .RX(RX), .Dato(data), .Dato_valido(valid));

    always @(posedge CLK) begin
        #1;
        if (valid) begin
            case (received)
                0: if (data !== 8'hA5) $fatal(1, "First UART byte: %h", data);
                1: if (data !== 8'h3C) $fatal(1, "Second UART byte: %h", data);
                2: if (data !== 8'hC3) $fatal(1, "Third UART byte: %h", data);
                default: $fatal(1, "Unexpected UART byte: %h", data);
            endcase
            received = received + 1;
        end
    end

    function [23:0] expected_color(input integer index);
        case (index)
            0: expected_color = 24'h400000;
            1: expected_color = 24'h004000;
            2: expected_color = 24'h000040;
            3: expected_color = 24'h404000;
            4: expected_color = 24'h400040;
            5: expected_color = 24'h004040;
            6: expected_color = 24'h404040;
            7: expected_color = 24'h104000;
        endcase
    endfunction

    task send_byte(input [7:0] value);
        integer bit_index;
        begin
            @(negedge CLK);
            RX = 0;
            repeat (CPB) @(negedge CLK);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                RX = value[bit_index];
                repeat (CPB) @(negedge CLK);
            end
            RX = 1;
            repeat (2 * CPB) @(negedge CLK);
        end
    endtask

    integer i;
    integer expected_column;
    integer expected_row;
    reg [23:0] held_color;
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            pixel = i;
            #1;
            expected_column = i / 8;
            expected_row = (expected_column % 2) ? 7 - (i % 8) : i % 8;
            if (column !== expected_column[4:0] || row !== expected_row[2:0])
                $fatal(1, "Mapping at pixel %0d: column=%0d row=%0d", i, column, row);
        end
        $display("PASS: all 256 zigzag coordinates");
        for (i = 0; i < 8; i = i + 1) begin
            @(negedge CLK);
            state = 0;
            switches = i;
            repeat (4) @(negedge CLK);
            if (color !== expected_color(i))
                $fatal(1, "Color %0d: got %h", i, color);
            held_color = color;
            state = 1;
            switches = (i + 1) % 8;
            repeat (4) @(negedge CLK);
            if (color !== held_color)
                $fatal(1, "Color changed during transmission");
        end
        $display("PASS: eight colors and frame retention");
        send_byte(8'hA5);
        if (received != 1) $fatal(1, "Missing first UART byte");
        RX = 0;
        repeat (10) @(negedge CLK);
        RX = 1;
        repeat (CPB) @(negedge CLK);
        if (received != 1) $fatal(1, "Short UART start pulse accepted");
        send_byte(8'h3C);
        send_byte(8'hC3);
        if (received != 3) $fatal(1, "Missing consecutive UART bytes");
        $display("PASS: UART bytes and short-start rejection");
        $finish;
    end
    initial begin
        #1000000;
        $fatal(1, "Test timeout");
    end
endmodule
