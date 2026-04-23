# every 5.minutes do
#   runner "Interactions::UpdateProjectRating.new.perform"
# end

every 5.minutes do
  runner "Interactions::FixVideos.new.perform"
end

every 2.hours do
  runner "system('sudo youtube-dl -U')"
end
