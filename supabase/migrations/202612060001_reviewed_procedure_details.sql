-- PREPARED ONLY. Explicit approval is required before any hosted execution.
-- Sources/review: docs/PROCEDURE_SOURCE_REVIEW.md and verification/procedure-content-review.json.
-- Corrects only reviewed details on three existing IDs. Bodies, titles, IDs,
-- location links, private records, grants and RLS are preserved. PROC002 is unverified.
begin;
do $review$
declare
  proposed record;
  current_details jsonb;
begin
  for proposed in
    select * from jsonb_to_recordset($procedures$[
  {
    "id": "PROC001",
    "before": {
      "requirements": [
        "Student identification or valid ID",
        "Required enrollment documents",
        "Completed enrollment form"
      ],
      "steps": [
        "Proceed to the designated enrollment or Registrar's office.",
        "Prepare and submit the required documents.",
        "Complete the necessary enrollment forms.",
        "Follow the instructions provided by the assigned staff.",
        "Wait for the enrollment transaction to be processed."
      ],
      "office": "Registrar's Office"
    },
    "patch": {
      "requirements": [
        "Freshmen: Senior High School report card (SF9) and certificate of good moral character.",
        "Transferees: honorable dismissal/eligibility to transfer and transcript for evaluation; apply for credit of subjects if applicable.",
        "PSA/NSO birth certificate as allowed by the Charter, two 2x2 photographs and the DNSC Self-Certification Form.",
        "Submit originals in a labelled brown envelope to the Registrar; retain clear copies. Consult the Charter for conditional civil-status, unreadable-certificate and clerical-correction documents.",
        "At the start of classes, submit SF10/Form 137-A or the official transcript with the required DNSC remarks, as applicable."
      ],
      "steps": [
        "Follow the admission schedule and the Charter checklist for your student category; prepare the applicable documents.",
        "After the NSTP Coordinator stage, transferees seeking subject credit obtain the application from the Registrar and approval from the Registrar/Program Chairperson; otherwise proceed to advising.",
        "Proceed to the Year Level Adviser for subject advising, then the Program Chairperson for enlistment.",
        "The Scholarship Coordinator and Registrar/Program Evaluator complete scholarship and enrollment tagging in the academic system.",
        "Wait for the official enrollment confirmation email and check enrolled subjects and schedules in the student portal.",
        "Follow SDSD/OSDS instructions for the semestral validation sticker and LIRC instructions for the LIRC ID."
      ],
      "office": "Admission and Student Records Division / Registrar's Office, Year Level Adviser and Program Chairperson",
      "reviewNote": "DNSC Citizen's Charter 2026, 1st edition, pp. 18-22 (undergraduate new/transferee enrollment). This summary is not the full conditional checklist; consult the official Charter and Registrar. Admission precedes enrollment. No fee or processing-time guarantee.",
      "verification": "official-web",
      "verifiedOn": "2026-12-06",
      "sourceIds": [
        "website"
      ]
    }
  },
  {
    "id": "PROC003",
    "before": {
      "requirements": [
        "Valid identification",
        "Completed document request form",
        "Student information needed for verification"
      ],
      "steps": [
        "Visit the Registrar's Office at the Administration Building.",
        "Ask for the appropriate document request form.",
        "Complete the required information.",
        "Submit the form and identification for verification.",
        "Follow the instructions provided by the office.",
        "Claim the requested document when it is ready."
      ],
      "office": "Registrar's Office"
    },
    "patch": {
      "requirements": [
        "Student ID or another valid ID and a completed Request for Credentials (RFC).",
        "Approved student clearance (once only) and any previously unsubmitted enrollment documents, when applicable to the request.",
        "Request Payment Slip, Official Receipt and documentary stamps where required for the requested document.",
        "Representatives need the student request, the prescribed notarized authorization/SPA or equivalent and both parties' identification; confirm the exact documents with the Registrar."
      ],
      "steps": [
        "Choose the document-specific Registrar service. For an online request, open the RFC link on the official Registrar page and await instructions; walk-in requests use the appropriate office form.",
        "Complete the RFC and applicable student clearance; submit outstanding enrollment documents.",
        "Obtain the Request Payment Slip and signatures from the clearance signatories where applicable.",
        "Pay the applicable assessed amount through the instructed official channel and obtain an Official Receipt.",
        "Submit the completed RFC, approved clearance and payment documents as instructed.",
        "Keep the claim stub/student copy and follow the Registrar's release instructions; representatives or courier requests require the additional authorization/arrangements."
      ],
      "office": "Registrar's Office (document processing); Cashiering Services Unit (applicable payment)",
      "reviewNote": "DNSC Citizen's Charter 2026, 1st edition, pp. 67-70; College Registrar website. Requirements vary by document and representative/courier arrangement. Use the official document-specific checklist; no fee or completion-date promise.",
      "verification": "official-web",
      "verifiedOn": "2026-12-06",
      "sourceIds": [
        "website"
      ]
    }
  },
  {
    "id": "PROC004",
    "before": {
      "requirements": [
        "Clearance form",
        "Valid identification",
        "Required signatures or confirmations"
      ],
      "steps": [
        "Obtain the appropriate clearance form.",
        "Visit the offices included in the clearance process.",
        "Present the form and required identification.",
        "Secure the necessary signatures or confirmations.",
        "Review the completed clearance form.",
        "Submit the completed clearance to the designated office."
      ],
      "office": "Administration Building"
    },
    "patch": {
      "requirements": [
        "Original student clearance form from the Registrar's window (or the Graduate School Office for the applicable graduate transaction).",
        "Signatures from the official signatories listed on that clearance form.",
        "Settle outstanding accountabilities and retain official payment proof if payment is applicable. Online LMS clearance is described for graduate students only."
      ],
      "steps": [
        "Obtain the appropriate student clearance form and confirm its signatories and purpose with the Registrar.",
        "Visit the signatories on the form and complete their checks; resolve missing enrollment documents where applicable.",
        "Present the original clearance at the Assessment window for the student-account check when required for your transaction.",
        "At the Cashier's window, present the clearance and settle any applicable assessed balance; obtain the Official Receipt and clearance approval.",
        "Check that the required signatures are complete and submit the approved clearance to the office handling your underlying transaction."
      ],
      "office": "Registrar's Office (form); Assessment Section and Cashiering Services Unit (financial clearance); signatories on the form",
      "reviewNote": "DNSC Citizen's Charter 2026, 1st edition, pp. 67-68 and 84-85. Assessment and Cashier approval are parts of clearance, not a complete universal signatory list. Online clearance must not be assumed available to undergraduates.",
      "verification": "official-web",
      "verifiedOn": "2026-12-06",
      "sourceIds": [
        "website"
      ]
    }
  }
]$procedures$::jsonb)
      as correction(id text, before jsonb, patch jsonb)
  loop
    select details into current_details from public.campus_content
      where id = proposed.id and kind = 'procedure' for update;
    if not found then
      raise exception 'Expected procedure % is absent; review before applying', proposed.id;
    end if;
    -- Exact relevant-field comparisons reject changed checklists, even if they
    -- contain the old array as a subset. Unrelated existing metadata is retained.
    if (current_details->'requirements', current_details->'steps', current_details->'office')
      is not distinct from
       (proposed.patch->'requirements', proposed.patch->'steps', proposed.patch->'office') then
      continue;
    end if;
    if (current_details->'requirements', current_details->'steps', current_details->'office')
      is distinct from
       (proposed.before->'requirements', proposed.before->'steps', proposed.before->'office') then
      raise exception 'Procedure % changed since review; no overwrite permitted', proposed.id;
    end if;
    update public.campus_content set details = current_details || proposed.patch
      where id = proposed.id;
  end loop;
end;
$review$;
commit;
