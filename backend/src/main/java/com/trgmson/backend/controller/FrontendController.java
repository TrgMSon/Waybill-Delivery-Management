package com.trgmson.backend.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class FrontendController {

    @GetMapping({"/login", "/shipments", "/workflow"})
    public String forwardToFrontend() {
        return "forward:/index.html";
    }
}
