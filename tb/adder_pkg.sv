package adder_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class adder_seq_item extends uvm_sequence_item;
        `uvm_object_utils(adder_seq_item)

        rand logic [7:0] a;
        rand logic [7:0] b;
        logic      [8:0] sum;

        function new(string name = "adder_seq_item");
            super.new(name);
        endfunction

        virtual function string convert2string();
            return $sformatf("a=0x%02h (%0d), b=0x%02h (%0d), sum=0x%03h (%0d)", a, a, b, b, sum, sum);
        endfunction
    endclass

    class adder_sequence extends uvm_sequence #(adder_seq_item);
        `uvm_object_utils(adder_sequence)

        int unsigned num_txns = 16;

        function new(string name = "adder_sequence");
            super.new(name);
        endfunction

        virtual task body();
            adder_seq_item req;

            // Directed edge case: 0 + 0
            req = adder_seq_item::type_id::create("req_zero");
            start_item(req);
            req.a = 8'h00;
            req.b = 8'h00;
            finish_item(req);

            // Directed edge case: 255 + 255 (carry-out)
            req = adder_seq_item::type_id::create("req_max");
            start_item(req);
            req.a = 8'hFF;
            req.b = 8'hFF;
            finish_item(req);

            // Randomized transactions
            for (int i = 0; i < num_txns; i++) begin
                req = adder_seq_item::type_id::create($sformatf("req_%0d", i));
                start_item(req);
                if (!req.randomize()) begin
                    `uvm_error("SEQ", "Randomization failed")
                end
                finish_item(req);
            end
        endtask
    endclass

    class adder_driver extends uvm_driver #(adder_seq_item);
        `uvm_component_utils(adder_driver)

        virtual adder_if vif;

        function new(string name = "adder_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual adder_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal("DRV", "Failed to get virtual interface vif")
            end
        endfunction

        virtual task run_phase(uvm_phase phase);
            adder_seq_item req;

            vif.rst_n    <= 1'b0;
            vif.valid_in <= 1'b0;
            vif.a        <= 8'h00;
            vif.b        <= 8'h00;

            repeat (3) @(posedge vif.clk);
            vif.rst_n <= 1'b1;
            @(posedge vif.clk);

            forever begin
                seq_item_port.get_next_item(req);
                @(posedge vif.clk);
                vif.valid_in <= 1'b1;
                vif.a        <= req.a;
                vif.b        <= req.b;

                @(posedge vif.clk);
                vif.valid_in <= 1'b0;
                seq_item_port.item_done();
            end
        endtask
    endclass

    class adder_monitor extends uvm_monitor;
        `uvm_component_utils(adder_monitor)

        virtual adder_if vif;
        uvm_analysis_port #(adder_seq_item) ap;

        function new(string name = "adder_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            ap = new("ap", this);
            if (!uvm_config_db#(virtual adder_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal("MON", "Failed to get virtual interface vif")
            end
        endfunction

        virtual task run_phase(uvm_phase phase);
            logic [7:0] captured_a;
            logic [7:0] captured_b;
            bit         pending;

            pending = 1'b0;
            forever begin
                @(posedge vif.clk);
                if (!vif.rst_n) begin
                    pending = 1'b0;
                end else begin
                    if (pending && vif.valid_out) begin
                        adder_seq_item item = adder_seq_item::type_id::create("mon_item");
                        item.a   = captured_a;
                        item.b   = captured_b;
                        item.sum = vif.sum;
                        ap.write(item);
                        pending = 1'b0;
                    end
                    if (vif.valid_in) begin
                        captured_a = vif.a;
                        captured_b = vif.b;
                        pending    = 1'b1;
                    end
                end
            end
        endtask
    endclass

    class adder_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(adder_scoreboard)

        uvm_analysis_imp #(adder_seq_item, adder_scoreboard) imp;
        int unsigned pass_cnt = 0;
        int unsigned fail_cnt = 0;

        function new(string name = "adder_scoreboard", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            imp = new("imp", this);
        endfunction

        virtual function void write(adder_seq_item item);
            logic [8:0] expected = {1'b0, item.a} + {1'b0, item.b};
            if (item.sum === expected) begin
                pass_cnt++;
                `uvm_info("SCB", $sformatf("PASS: %s", item.convert2string()), UVM_LOW)
            end else begin
                fail_cnt++;
                `uvm_error("SCB", $sformatf("FAIL: %s (expected 0x%03h)", item.convert2string(), expected))
            end
        endfunction

        virtual function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("SCB", $sformatf("Summary: %0d passed, %0d failed", pass_cnt, fail_cnt), UVM_LOW)
        endfunction
    endclass

    class adder_agent extends uvm_agent;
        `uvm_component_utils(adder_agent)

        uvm_sequencer #(adder_seq_item) sqr;
        adder_driver                    drv;
        adder_monitor                   mon;

        function new(string name = "adder_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sqr = uvm_sequencer#(adder_seq_item)::type_id::create("sqr", this);
            drv = adder_driver::type_id::create("drv", this);
            mon = adder_monitor::type_id::create("mon", this);
        endfunction

        virtual function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            drv.seq_item_port.connect(sqr.seq_item_export);
        endfunction
    endclass

    class adder_env extends uvm_env;
        `uvm_component_utils(adder_env)

        adder_agent      agent;
        adder_scoreboard scb;

        function new(string name = "adder_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agent = adder_agent::type_id::create("agent", this);
            scb   = adder_scoreboard::type_id::create("scb", this);
        endfunction

        virtual function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agent.mon.ap.connect(scb.imp);
        endfunction
    endclass

    class adder_test extends uvm_test;
        `uvm_component_utils(adder_test)

        adder_env env;

        function new(string name = "adder_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = adder_env::type_id::create("env", this);
        endfunction

        virtual task run_phase(uvm_phase phase);
            adder_sequence seq;
            phase.raise_objection(this);
            seq = adder_sequence::type_id::create("seq");
            seq.start(env.agent.sqr);
            #40;
            phase.drop_objection(this);
        endtask
    endclass
endpackage
