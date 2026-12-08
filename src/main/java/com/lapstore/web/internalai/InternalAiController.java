package com.lapstore.web.internalai;

import com.lapstore.config.Portal;
import com.lapstore.internalai.InternalAiAccess;
import com.lapstore.internalai.InternalAiService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@Controller
@RequestMapping({"/staff/sales/ai","/staff/consult/ai","/staff/warehouse/ai","/admin/ai"})
public class InternalAiController {
    private final InternalAiService conversations;
    public record Send(String requestId,String content) {}
    public record Error(String message) {}
    public InternalAiController(InternalAiService conversations){this.conversations=conversations;}
    @GetMapping String page(HttpServletRequest request, Authentication auth, Model model){
        var access=access(request,auth);
        model.addAttribute("aiBase",access.portal().prefix()+"/ai");
        model.addAttribute("aiWarehouse",access.warehouse());model.addAttribute("aiSales",access.sales());model.addAttribute("aiAdmin",access.admin());
        model.addAttribute("nav",access.portal().name().toLowerCase());model.addAttribute("navPath",access.portal().prefix()+"/ai");
        return "internalai/chat";
    }
    @PostMapping("/conversations") @ResponseBody
    InternalAiService.Snapshot start(HttpServletRequest request,Authentication auth){return conversations.start(request.getSession().getId(),access(request,auth));}
    @GetMapping("/conversations/{id}") @ResponseBody
    InternalAiService.Snapshot state(@PathVariable String id,HttpServletRequest request,Authentication auth){return conversations.state(request.getSession().getId(),access(request,auth),id);}
    @PostMapping("/conversations/{id}/messages") @ResponseBody
    InternalAiService.Snapshot send(@PathVariable String id,@RequestBody Send body,HttpServletRequest request,Authentication auth){return conversations.send(request.getSession().getId(),access(request,auth),id,body.requestId(),body.content());}
    @PostMapping("/conversations/{id}/end") @ResponseBody
    java.util.Map<String,Boolean> end(@PathVariable String id,HttpServletRequest request,Authentication auth){conversations.end(request.getSession().getId(),access(request,auth),id);return java.util.Map.of("ended",true);}
    private InternalAiAccess access(HttpServletRequest request,Authentication auth){
        var portal=Portal.byPort(request.getLocalPort()).orElseThrow(()->new AccessDeniedException("Cổng không hợp lệ"));
        if(!request.getRequestURI().startsWith(portal.prefix()+"/ai"))throw new AccessDeniedException("Sai cổng truy cập");
        return InternalAiAccess.of(auth,portal);
    }
    @ExceptionHandler(ResponseStatusException.class) @ResponseBody
    org.springframework.http.ResponseEntity<Error> error(ResponseStatusException e){return org.springframework.http.ResponseEntity.status(e.getStatusCode()).body(new Error(e.getReason()));}
    @ExceptionHandler(AccessDeniedException.class) @ResponseBody @ResponseStatus(HttpStatus.FORBIDDEN)
    Error forbidden(){return new Error("Bạn không có quyền truy cập dữ liệu hoặc hội thoại này.");}
}
