package com.management.ticket.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class SpaController {

    @GetMapping({"/", "/tickets"})
    public String forwardToFrontend() {
        return "forward:/index.html";
    }
}
