package com.lapstore.staff.repo;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.staff.domain.ShiftAssignment;

public interface ShiftAssignmentRepository extends JpaRepository<ShiftAssignment, Long> {

    @EntityGraph(attributePaths = { "staff", "shiftTemplate", "branch" })
    List<ShiftAssignment> findByWorkDateBetweenOrderByWorkDateAscIdAsc(LocalDate from, LocalDate to);

    /** Ca của một nhân viên trong ngày (trừ ca đã hủy), để kiểm tra trùng giờ. */
    @EntityGraph(attributePaths = "shiftTemplate")
    List<ShiftAssignment> findByStaff_IdAndWorkDateAndStatusNot(Long staffId, LocalDate workDate, String status);

    @EntityGraph(attributePaths = { "staff", "shiftTemplate", "branch" })
    List<ShiftAssignment> findByStaff_UsernameAndWorkDateAndStatusNotOrderByIdAsc(
            String username, LocalDate workDate, String status);

    @EntityGraph(attributePaths = { "staff", "shiftTemplate", "branch" })
    java.util.Optional<ShiftAssignment> findByIdAndStaff_UsernameAndWorkDateAndStatus(
            Long id, String username, LocalDate workDate, String status);

    @EntityGraph(attributePaths = { "staff", "shiftTemplate", "branch" })
    Optional<ShiftAssignment> findByIdAndStaff_Username(Long id, String username);

    @EntityGraph(attributePaths = { "staff", "shiftTemplate", "branch" })
    Optional<ShiftAssignment> findDetailById(Long id);

    boolean existsByStaff_IdAndWorkDateAndShiftTemplate_Id(Long staffId, LocalDate workDate, Long shiftTemplateId);

    boolean existsByStaff_IdAndWorkDateAndShiftTemplate_IdAndIdNot(
            Long staffId, LocalDate workDate, Long shiftTemplateId, Long id);

    @Query("select count(l) > 0 from LeaveRequest l where l.shiftAssignment.id = :assignmentId")
    boolean hasLeaveRequest(@Param("assignmentId") Long assignmentId);

    @Query("select distinct l.shiftAssignment.id from LeaveRequest l where l.shiftAssignment.id in :ids")
    Set<Long> findIdsWithLeaveRequest(@Param("ids") Collection<Long> ids);

}
