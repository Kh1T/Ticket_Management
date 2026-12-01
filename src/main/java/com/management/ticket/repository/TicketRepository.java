package com.management.ticket.repository;

import com.management.ticket.entity.Ticket;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface TicketRepository extends JpaRepository<Ticket, Long> {

    List<Ticket> findAllByRecordStatus(int recordStatus);

    Optional<Ticket> findByIdAndRecordStatus(Long id, int recordStatus);
}
