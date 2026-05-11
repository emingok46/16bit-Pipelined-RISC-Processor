`timescale 1ns / 1ps

module cpu_tb;

    reg clk;
    reg rst;

    // İşlemciyi Çağır
    cpu uut (
        .clk(clk),
        .rst(rst)
    );

    // 1. SAAT SİNYALİ (CLOCK)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns Periyot
    end

    // 2. TEST SENARYOSU VE HAKEM KONTROLÜ
    initial begin
        // Reset At
        rst = 1;
        #10;
        rst = 0;
        
        $display("----------------------------------------------------------------");
        $display("SIMULASYON BASLADI - CPU HAREKETLERI IZLENIYOR...");
        $display("----------------------------------------------------------------");

        // İşlemcinin programı bitirmesi için süre tanı (örn: 1000ns)
        #1000;

        $display("----------------------------------------------------------------");
        $display("SIMULASYON BITTI. SONUC KONTROLU YAPILIYOR...");
        
        // --- KONTROL 1: Data Memory Testi (Adres 10'da 9 olmalı) ---
        // SW R5, 10(R0) komutunun sonucu
        if (uut.DM.memory[10] == 16'd9) begin
            $display("[BASARILI] Data Memory Testi: Adres 10'da '9' degeri var.");
        end else begin
            $display("[HATA] Data Memory Testi: Adres 10'da '%d' var. (Beklenen: 9)", uut.DM.memory[10]);
        end

        // --- KONTROL 2: Register Testi (R6'da 9 olmalı) ---
        // LW R6, 10(R0) komutunun sonucu
        if (uut.RF.registers[6] == 16'd9) begin
            $display("[BASARILI] Register Testi: R6 register'inda '9' degeri var.");
        end else begin
            $display("[HATA] Register Testi: R6 register'inda '%d' var. (Beklenen: 9)", uut.RF.registers[6]);
        end

        // --- KONTROL 3: JAL/JR Testi (R5'te 9 olmalı) ---
        // Fonksiyondan dönüp R5'e 9 ekleme testi
        if (uut.RF.registers[5] == 16'd9) begin
            $display("[BASARILI] JAL/JR Testi: R5 register'inda '9' degeri var.");
        end else begin
            $display("[HATA] JAL/JR Testi: R5 register'inda '%d' var. (Beklenen: 9)", uut.RF.registers[5]);
        end

        $display("----------------------------------------------------------------");
        $finish; // Simülasyonu kapat
    end

    // 3. ANLIK LOGLAMA (Her Clock'ta Ekrana Yaz)
    // Bu kısım Tcl Console'da işlemcinin her adımını tablo gibi gösterir.
    initial begin
        $monitor("Time: %3d ns | PC: %d | Instr: %h | R4: %d | R5: %d | R6: %d | DM[10]: %d", 
                 $time, 
                 uut.PC.pc_out, 
                 uut.instruction_IF, 
                 uut.RF.registers[4], // Subroutine içindeki değer
                 uut.RF.registers[5], // Dönüş değeri
                 uut.RF.registers[6], // Memory'den okunan
                 uut.DM.memory[10]    // Memory'ye yazılan
        );
    end

endmodule