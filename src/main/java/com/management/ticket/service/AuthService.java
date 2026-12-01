package com.management.ticket.service;

import com.management.ticket.dto.RegisterRequest;
import com.management.ticket.entity.AppUser;
import com.management.ticket.exception.UsernameAlreadyExistsException;
import com.management.ticket.repository.AppUserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    private final AppUserRepository appUserRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(AppUserRepository appUserRepository, PasswordEncoder passwordEncoder) {
        this.appUserRepository = appUserRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public AppUser register(RegisterRequest request) {
        if (appUserRepository.existsByUsername(request.getUsername())) {
            throw new UsernameAlreadyExistsException(request.getUsername());
        }
        AppUser user = new AppUser(request.getUsername(), passwordEncoder.encode(request.getPassword()));
        return appUserRepository.save(user);
    }
}
