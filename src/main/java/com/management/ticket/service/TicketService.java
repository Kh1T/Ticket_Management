package com.management.ticket.service;

import com.management.ticket.dto.TicketRequest;
import com.management.ticket.entity.Ticket;
import com.management.ticket.exception.TicketNotFoundException;
import com.management.ticket.repository.TicketRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class TicketService {

    private final TicketRepository ticketRepository;

    public TicketService(TicketRepository ticketRepository) {
        this.ticketRepository = ticketRepository;
    }

    public List<Ticket> getAllTickets() {
        return ticketRepository.findAllByRecordStatus(Ticket.ACTIVE);
    }

    public Ticket getTicketById(Long id) {
        return ticketRepository.findByIdAndRecordStatus(id, Ticket.ACTIVE)
                .orElseThrow(() -> new TicketNotFoundException(id));
    }

    public Ticket createTicket(TicketRequest request) {
        Ticket ticket = new Ticket();
        copyRequestToTicket(request, ticket);
        return ticketRepository.save(ticket);
    }

    public Ticket updateTicket(Long id, TicketRequest request) {
        Ticket ticket = getTicketById(id);
        copyRequestToTicket(request, ticket);
        return ticketRepository.save(ticket);
    }

    public void deleteTicket(Long id) {
        Ticket ticket = getTicketById(id);
        ticket.markAsDeleted();
        ticketRepository.save(ticket);
    }

    private void copyRequestToTicket(TicketRequest request, Ticket ticket) {
        ticket.setTitle(request.getTitle());
        ticket.setDescription(request.getDescription());
        ticket.setStatus(request.getStatus());
        ticket.setPriority(request.getPriority());
    }
}
